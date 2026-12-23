-- Project generators: <leader>pn picks a cookiecutter template from cookiecutters/
-- and creates a new project from it. Add one by dropping a cookiecutter folder there.
local COOKIECUTTER_DIR = vim.fn.stdpath("config") .. "/cookiecutters"

local function template_names()
    local names = {}
    for _, config_file in ipairs(vim.fn.glob(COOKIECUTTER_DIR .. "/*/cookiecutter.json", false, true)) do
        table.insert(names, vim.fn.fnamemodify(config_file, ":h:t"))
    end
    table.sort(names)
    return names
end

local function run_cookiecutter(template_name, target_dir)
    vim.cmd("botright new")
    -- argument list, not a shell string: the folder name is typed by the user
    vim.fn.jobstart(
        { "cookiecutter", COOKIECUTTER_DIR .. "/" .. template_name, "--output-dir", target_dir },
        { term = true }
    )
    vim.cmd.startinsert() -- cookiecutter asks its questions in this window
end

local function ask_target_dir(template_name)
    vim.ui.input({ prompt = "Create in folder: ", default = vim.fn.getcwd(), completion = "dir" }, function(target_dir)
        if not target_dir or target_dir == "" then return end
        run_cookiecutter(template_name, vim.fn.expand(target_dir))
    end)
end

local function new_project()
    if vim.fn.executable("cookiecutter") == 0 then
        vim.notify("cookiecutter is not installed (package: python-cookiecutter)", vim.log.levels.ERROR)
        return
    end
    local names = template_names()
    if #names == 0 then
        vim.notify("no templates in " .. COOKIECUTTER_DIR, vim.log.levels.WARN)
        return
    end
    vim.ui.select(names, { prompt = "Project template" }, function(template_name)
        if template_name then ask_target_dir(template_name) end
    end)
end

vim.keymap.set("n", "<leader>pn", new_project, { desc = "New project from template" })
vim.api.nvim_create_user_command("NewProject", new_project, { desc = "New project from a cookiecutter template" })
