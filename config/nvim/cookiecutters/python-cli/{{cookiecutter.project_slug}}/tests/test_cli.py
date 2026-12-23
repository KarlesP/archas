from {{ cookiecutter.package_name }}.cli import greeting, main


def test_greeting_names_the_caller():
    assert greeting("demo") == "Hello from demo"


def test_main_succeeds_without_arguments():
    assert main([]) == 0


def test_main_rejects_unexpected_arguments():
    assert main(["extra"]) == 2
