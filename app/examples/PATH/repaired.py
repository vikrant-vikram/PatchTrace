def read_user_file(name):
    base = "/srv/app/public"
    safe = os.path.basename(name)
    path = os.path.join(base, safe)
    with open(path, "r") as fh:
        return fh.read()
