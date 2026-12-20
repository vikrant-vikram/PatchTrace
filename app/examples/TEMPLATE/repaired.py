def greet(request):
    name = request.args.get("name")
    return render_template("greet.html", name=name)
