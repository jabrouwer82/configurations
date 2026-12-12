-- [[: jump to prev command (OSC 133 B = end-of-prompt / command start)
-- ]]: jump to line before next prompt (OSC 133 A), or end of buffer
-- Together [[V]] selects a full command + output block.
local cmd_ns = vim.api.nvim_create_namespace('nvim.terminal.command')
local prompt_ns = vim.api.nvim_create_namespace('nvim.terminal.prompt') -- same ns as defaults

vim.api.nvim_create_autocmd('TermRequest', {
  group = vim.api.nvim_create_augroup('terminal_command_marks', {}),
  callback = function(ev)
    if string.match(ev.data.sequence, '^\027]133;B') then
      local lnum = ev.data.cursor[1]
      if lnum >= 1 then
        vim.api.nvim_buf_set_extmark(ev.buf, cmd_ns, lnum - 1, 0, { right_gravity = false })
      end
    end
  end,
})

vim.api.nvim_create_autocmd('TermOpen', {
  group = vim.api.nvim_create_augroup('terminal_command_nav', {}),
  callback = function(ev)
    vim.keymap.set({ 'n', 'x', 'o' }, '[[', function()
      local count = vim.v.count1
      local row, col = unpack(vim.api.nvim_win_get_cursor(0))
      local marks = vim.api.nvim_buf_get_extmarks(ev.buf, cmd_ns, { row - 2, col }, 0, { limit = count })
      if #marks > 0 then
        local m = marks[math.min(#marks, count)]
        vim.api.nvim_win_set_cursor(0, { m[2] + 1, m[3] })
      end
    end, { buffer = ev.buf, desc = 'Jump [count] shell commands backward' })

    vim.keymap.set({ 'n', 'x', 'o' }, ']]', function()
      local count = vim.v.count1
      local row, col = unpack(vim.api.nvim_win_get_cursor(0))
      local marks = vim.api.nvim_buf_get_extmarks(ev.buf, prompt_ns, { row, col }, -1, { limit = count })
      if #marks > 0 then
        local m = marks[math.min(#marks, count)]
        -- m[2] is 0-based row of next prompt; one line before = that same value as 1-based
        local target = m[2]
        vim.api.nvim_win_set_cursor(0, { math.max(1, target), 0 })
      else
        vim.api.nvim_win_set_cursor(0, { vim.api.nvim_buf_line_count(ev.buf), 0 })
      end
    end, { buffer = ev.buf, desc = 'Jump before next prompt / end of command output' })
  end,
})
