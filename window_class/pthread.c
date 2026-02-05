#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

DWORD Sum = 0;  // shared data

DWORD WINAPI Summation(LPVOID Param)
{
    DWORD Upper = *(DWORD*)Param;

    printf("Thread %lu: calculating sum from 1 to %lu...\n",
           GetCurrentThreadId(), Upper);

    for (DWORD i = 1; i <= Upper; i++) {
        Sum += i;
        Sleep(100);  // slow down so you can see the threads in Process Explorer
    }

    printf("Thread %lu: completed\n", GetCurrentThreadId());
    return 0;
}

int main(int argc, char *argv[])
{
    if (argc != 2) {
        printf("Usage: %s <number>\n", argv[0]);
        return 1;
    }

    DWORD Param = (DWORD)atoi(argv[1]);

    HANDLE threadHandles[10];
    DWORD threadIds[10];

    printf("Main: Creating 10 threads...\n");
    Sleep(3000);  // Delay so you can open Process Explorer first

    for (int i = 0; i < 10; i++) {
        threadHandles[i] = CreateThread(
            NULL,
            0,
            Summation,
            &Param,
            0,
            &threadIds[i]
        );

        if (threadHandles[i] == NULL) {
            printf("Error creating thread %d: %d\n", i, GetLastError());
            return 1;
        }

        printf("Main: Thread %d created, TID = %lu\n", i, threadIds[i]);
    }

    printf("Main: Waiting for all threads to finish...\n");
    WaitForMultipleObjects(10, threadHandles, TRUE, INFINITE);

    for (int i = 0; i < 10; i++) {
        CloseHandle(threadHandles[i]);
    }

    printf("Main: All threads completed.\n");
    printf("Final Sum = %lu\n", Sum);
    printf("Press Enter to exit...\n");
    getchar();

    return 0;
}
