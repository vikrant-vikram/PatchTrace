def fetch_avatar(url):
    if not is_allowed_url(url):
        raise ValueError("blocked host")
    return requests.get(url, timeout=5)
