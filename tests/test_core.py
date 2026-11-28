from cc_hello import greet


def test_greet():
    assert greet("Kim") == "Hello, Kim! (from cc-hello)"


def test_cli(capsys, monkeypatch):
    from cc_hello import cli

    monkeypatch.setattr("sys.argv", ["cc-hello", "Lee"])
    cli.main()
    assert capsys.readouterr().out.strip() == "Hello, Lee! (from cc-hello)"
