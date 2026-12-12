local vim = vim
local fn = vim.fn
local map = vim.keymap.set

-- Bootstrap lazy.nvim
local lazypath = fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = ";"
vim.g.maplocalleader = "//"

-- Highlight debugging.
-- noremap <leader>` :echo "hi<" . synIDattr(synID(line("."),col("."),1),"name") . '> trans<'
--   \ . synIDattr(synID(line("."),col("."),0),"name") . "> lo<"
--   \ . synIDattr(synIDtrans(synID(line("."),col("."),1)),"name") . ">"<CR>
map("n", "<leader>`", ":Inspect<cr>", { desc = "Debug highlight group." })

vim.diagnostic.config({
  virtual_text = {
    source = "if_many",
  },
  float = {
    border = { "▛", "▀", "▜", "▐", "▟", "▄", "▙", "▌" },
    source = "if_many",
  },
  jump = {
    float = {
      border = { "▛", "▀", "▜", "▐", "▟", "▄", "▙", "▌" },
      source = "if_many",
    },
  },
})

local char_to_hex = function(c)
  return string.format("%%%02X", string.byte(c))
end

local function urlencode(url)
  if url == nil then
    return
  end
  url = url:gsub("\n", "\r\n")
  url = url:gsub("([^%w ])", char_to_hex)
  url = url:gsub(" ", "+")
  return url
end

---@alias ConnectionStringFn fun(): string?

---@type table<string, string>
local secrets_cache = {}

---@param chamber_service string
---@param key string
---@return string?
function Chamber(chamber_service, key)
  local cache_key = chamber_service .. "/" .. key

  if secrets_cache[cache_key] then
    return secrets_cache[cache_key]
  end

  local parameter_name = string.format("/%s/%s", chamber_service, key)
  local cmd = string.format(
    "aws ssm get-parameter --name %q --with-decryption --query 'Parameter.Value' --output text",
    parameter_name
  )

  local result = vim.fn.trim(vim.fn.system(cmd))

  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to read secret: " .. parameter_name, vim.log.levels.ERROR)
    return nil
  end

  secrets_cache[cache_key] = result
  return result
end

function ClearSecretsCache()
  secrets_cache = {}
end

---@class ParsedJdbc
---@field hostname string
---@field port? number
---@field dbname string

---@param jdbc_url string
---@return ParsedJdbc?
function ParseJdbcUrl(jdbc_url)
  -- Try with port first
  local hostname, port, dbname = jdbc_url:match("jdbc:postgresql://([^:/]+):(%d+)/([^?]+)")

  -- If no match, try without port
  if not hostname then
    hostname, dbname = jdbc_url:match("jdbc:postgresql://([^:/]+)/([^?]+)")
  end

  if not hostname then
    vim.notify("Failed to parse JDBC URL: " .. jdbc_url, vim.log.levels.ERROR)
    return nil
  end

  return {
    hostname = hostname,
    port = port and tonumber(port),
    dbname = dbname,
  }
end

---@param service string
---@param user_key string
---@param jdbc_url_key string
---@param withSsl? boolean
---@return ConnectionStringFn
function RdsIamConnectionStringFromChamber(service, user_key, jdbc_url_key, withSsl)
  return function()
    local user = Chamber(service, user_key)
    local jdbc_url = Chamber(service, jdbc_url_key)

    if not user or not jdbc_url then
      vim.notify("Failed to retrieve secrets for " .. service, vim.log.levels.ERROR)
      return nil
    end

    local db = ParseJdbcUrl(jdbc_url)
    if not db then
      vim.notify(
        "Failed to to configure rds iam connection string for " .. service .. "/" .. jdbc_url_key,
        vim.log.levels.ERROR
      )
      return nil
    end
    return RdsIamConnectionString(user, db.hostname, db.dbname, db.port, withSsl)()
  end
end

---@param service string
---@param user_key string
---@param password_key string
---@param jdbc_url_key string
---@param withSsl? boolean
---@return ConnectionStringFn
function PgConnectionStringFromChamber(service, user_key, password_key, jdbc_url_key, withSsl)
  return function()
    local user = Chamber(service, user_key)
    local password = Chamber(service, password_key)
    local jdbc_url = Chamber(service, jdbc_url_key)

    if not user or not password or not jdbc_url then
      vim.notify("Failed to retrieve secrets for " .. service, vim.log.levels.ERROR)
      return nil
    end

    local db = ParseJdbcUrl(jdbc_url)
    if not db then
      vim.notify(
        "Failed to to configure pg connection string for " .. service .. "/" .. jdbc_url_key,
        vim.log.levels.ERROR
      )
      return nil
    end

    return PgConnectionString(user, password, db.hostname, db.dbname, db.port, withSsl)
  end
end

---@param user string
---@param hostname string
---@param dbname string
---@param port? number
---@param withSsl? boolean
---@return ConnectionStringFn
function RdsIamConnectionString(user, hostname, dbname, port, withSsl)
  return function()
    local region = vim.fn.trim(vim.fn.system("aws configure get region"))
    local cmd = string.format(
      "aws rds generate-db-auth-token --hostname %s --port %d --username %s --region %s",
      hostname,
      port,
      user,
      region
    )
    local token = vim.fn.trim(vim.fn.system(cmd))
    return PgConnectionString(user, token, hostname, dbname, port, withSsl)
  end
end

---@param user string
---@param password string
---@param hostname string
---@param dbname string
---@param port? number
---@param withSsl? boolean
---@return string
function PgConnectionString(user, password, hostname, dbname, port, withSsl)
  local encodedPassword = urlencode(password)
  local ret
  if not port then
    ret = string.format(
      "postgresql://%s:%s@%s/%s",
      user,
      encodedPassword,
      hostname,
      dbname
    )
  else
    ret = string.format(
      "postgresql://%s:%s@%s:%d/%s",
      user,
      encodedPassword,
      hostname,
      port,
      dbname
    )
  end
  if withSsl then
    ret = string.format(
      "%s??sslmode=verify-full&sslrootcert=%s",
      ret,
        "$HOME/.aws/global-bundle.pem"
    )
  end
  return ret
end

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "jacob" } },
  -- automatically check for plugin updates
  checker = {
    enabled = true,
    frequency = 86400,
    notify = false,
  },
  change_detection = {
    notify = false,
  },
})
