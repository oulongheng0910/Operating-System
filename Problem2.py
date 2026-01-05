import threading

# Define semaphores with initial values
a = threading.Semaphore(1)
b = threading.Semaphore(0)
c = threading.Semaphore(0)

# Shared output list to collect printed characters
output = []

def process1():
    try:
        a.acquire()
        output.append("H")
        output.append("E")
        b.release()
    except Exception as e:
        print(f"Error in Process 1: {e}")

def process2():
    try:
        b.acquire()
        output.append("L")
        c.release()
    except Exception as e:
        print(f"Error in Process 2: {e}")

def process3():
    try:
        c.acquire()
        output.append("L")
        output.append("O")
    except Exception as e:
        print(f"Error in Process 3: {e}")

try:
    # Create threads for each process
    t1 = threading.Thread(target=process1)
    t2 = threading.Thread(target=process2)
    t3 = threading.Thread(target=process3)

    # Start threads
    t1.start()
    t2.start()
    t3.start()

    # Wait for all threads to complete
    t1.join()
    t2.join()
    t3.join()

    # Print the final output
    print("".join(output))

except Exception as e:
    print(f"Unexpected error in main thread: {e}")