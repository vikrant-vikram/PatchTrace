def render_greeting(name):
    return mark_safe("<div>Hello " + escape(name) + "</div>")
