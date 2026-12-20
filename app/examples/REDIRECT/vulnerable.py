def do_login(request):
    next_url = request.args.get("next")
    return redirect(next_url or "/")
