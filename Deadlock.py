import threading
import time

lockA = threading.Lock()
lockB = threading.Lock()

def transfer_deadlock(from_acc, to_acc):
    print(f"{threading.current_thread().name} locking {from_acc}")
    from_acc.acquire()
    time.sleep(1)

    print(f"{threading.current_thread().name} waiting for {to_acc}")
    to_acc.acquire()

    print("Transfer completed")

    to_acc.release()
    from_acc.release()

t1 = threading.Thread(target=transfer_deadlock, args=(lockA, lockB), name="Thread-1")
t2 = threading.Thread(target=transfer_deadlock, args=(lockB, lockA), name="Thread-2")

t1.start()
t2.start()

t1.join()
t2.join()
