def fetch_avatar(url):
    return requests.get(url, timeout=5)
