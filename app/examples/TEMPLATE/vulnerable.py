def greet(request):
    name = request.args.get("name")
    return render_template_string("Hello " + name)
