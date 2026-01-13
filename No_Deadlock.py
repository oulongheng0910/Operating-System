import threading
import time

lockA = threading.Lock()
lockB = threading.Lock()

def transfer_safe(lock1, lock2):
    first, second = sorted([lock1, lock2], key=id)

    with first:
        time.sleep(1)
        with second:
            print(f"{threading.current_thread().name} transfer successful")

t1 = threading.Thread(target=transfer_safe, args=(lockA, lockB), name="Thread-1")
t2 = threading.Thread(target=transfer_safe, args=(lockB, lockA), name="Thread-2")

t1.start()
t2.start()

t1.join()
t2.join()
