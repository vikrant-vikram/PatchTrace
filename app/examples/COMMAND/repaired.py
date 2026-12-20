def ping_host(host):
    return subprocess.run(["ping", "-c1", host], check=False)
