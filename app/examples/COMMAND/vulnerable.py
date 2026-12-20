def ping_host(host):
    return os.system("ping -c1 " + host)
