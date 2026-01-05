import threading
import time
import random

# Shared buffer (100 particle slots)
buffer = []
BUFFER_CAPACITY = 100

# Semaphores
space = threading.Semaphore(BUFFER_CAPACITY)   # initially 100 spaces
particles = threading.Semaphore(0)             # initially 0 particles
lock = threading.Semaphore(1)                  # mutual exclusion

# Stop condition
MAX_PAIRS = 10   # stop after 10 pairs
produced_pairs = 0
consumed_pairs = 0

def producer(producer_id):
    global produced_pairs
    while True:
        # Check stop condition
        if produced_pairs >= MAX_PAIRS:
            break

        # Rule 1: must have 2 spaces available
        space.acquire()
        space.acquire()

        # Simulate production of a pair
        p1 = f"P1_from_{producer_id}"
        p2 = f"P2_from_{producer_id}"
        time.sleep(random.uniform(0.1, 0.3))  # production delay

        # Rule 2 & 3: store pair consecutively, never exceed capacity
        lock.acquire()
        if produced_pairs < MAX_PAIRS and len(buffer) <= BUFFER_CAPACITY - 2:
            buffer.append(p1)
            buffer.append(p2)
            produced_pairs += 1
            print(f"Producer {producer_id} produced pair #{produced_pairs}: {p1}, {p2} | Buffer size: {len(buffer)}")
        lock.release()

        # Rule 4: signal 2 particles are available
        particles.release()
        particles.release()

def consumer():
    global consumed_pairs
    while True:
        # Check stop condition
        if consumed_pairs >= MAX_PAIRS:
            break

        # Rule 4: must have 2 particles available
        particles.acquire()
        particles.acquire()

        # Critical section: fetch pair
        lock.acquire()
        if consumed_pairs < MAX_PAIRS and len(buffer) >= 2:
            p1 = buffer.pop(0)
            p2 = buffer.pop(0)
            consumed_pairs += 1
            print(f"Consumer packaged pair #{consumed_pairs}: {p1}, {p2} | Buffer size: {len(buffer)}")
        lock.release()

        # Signal 2 spaces are now free
        space.release()
        space.release()

        time.sleep(random.uniform(0.2, 0.4))  # packaging delay

# Launch multiple producers and one consumer
producer_threads = [threading.Thread(target=producer, args=(i,)) for i in range(3)]
consumer_thread = threading.Thread(target=consumer)

for t in producer_threads:
    t.start()
consumer_thread.start()

for t in producer_threads:
    t.join()
consumer_thread.join()

print("Simulation finished ✅")