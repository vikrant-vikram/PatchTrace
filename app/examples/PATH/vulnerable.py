def read_user_file(name):
    base = "/srv/app/public"
    path = os.path.join(base, name)
    with open(path, "r") as fh:
        return fh.read()
