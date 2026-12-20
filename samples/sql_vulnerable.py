def lookup_label(cursor, key):
    cursor.execute("SELECT label FROM samples WHERE k = '" + key + "'")
    return cursor.fetchall()
