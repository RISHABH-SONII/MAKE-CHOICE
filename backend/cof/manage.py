import psycopg2
from .config import config
from datetime import date

def alter(commands):
    #commands = (""" """, """ """)
    conn = None
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()

        for command in commands:
            cur.execute(command)

        cur.close()
        conn.commit()
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()


def insert(sql,value):
    """ insert a single row """
    #calling
    #insert("INSERT INTO vendors(c1,c2) VALUES(%s,%s) RETURNING id;",("v1","v2",))

    conn = None
    vendor_id = None
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()

        cur.execute(sql, value)
        print("The number of rows inserted: ", cur.rowcount)

        conn.commit()
        cur.close()
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()

def update(sql):
    """ insert a single row """
    #calling
    #insert("INSERT INTO vendors(c1,c2) VALUES(%s,%s) RETURNING id;",("v1","v2",))

    conn = None
    vendor_id = None
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()

        cur.execute(sql)
        print("The number of rows inserted: ", cur.rowcount)

        conn.commit()
        cur.close()
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()

def insert_list(sql,value_list):

    conn = None
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()

        cur.executemany(sql,vendor_list)
        conn.commit()

        cur.close()
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()


def select(query):
    conn = None
    res = []
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()

        cur.execute(query)
        print("The number of rows: ", cur.rowcount)
        res = cur.fetchall()
        conn.commit()

        cur.close()

    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()
    return res


def delete(query,value_list):

    #calling
    #delete("DELETE FROM table WHERE c1 = %s and c2 = %s", (v1,v2,))

    conn = None
    res = []
    try:
        params = config()
        conn = psycopg2.connect(**params)
        cur = conn.cursor()
        cur.execute(query,value_list)
        print("The number of rows deleted: ", cur.rowcount)
        res = cur.fetchall()

        cur.close()

    except (Exception, psycopg2.DatabaseError) as error:
        print(error)
    finally:
        if conn is not None:
            conn.close()

if __name__ == '__main__':
    select("SELECT * FROM users")
