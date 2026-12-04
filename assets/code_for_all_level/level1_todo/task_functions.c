#include <stdio.h>
#include <string.h>
#include "task_functions.h"

char tasks[MAX_TASKS][50];
int done[MAX_TASKS];
int taskCount = 0;

void addTask() {
    if (taskCount >= MAX_TASKS) {
        printf("List is full.\n");
        return;
    }

    printf("Enter task: ");
    fgets(tasks[taskCount], 50, stdin);
    tasks[taskCount][strcspn(tasks[taskCount], "\n")] = '\0';

    done[taskCount] = 0;
    taskCount++;
    printf("Task added!\n");
}

void viewTasks() {
    for (int i = 0; i < taskCount; i++) {
        if (done[i] == 1)
            printf("[x] %s\n", tasks[i]);
        else
            printf("[i] %s\n", tasks[i]);
    }
}

void completeTask() {
    int n;
    printf("Task number: ");
    scanf("%d", &n);
    if (n < 1 || n > taskCount) {          // extra safety check
        printf("Invalid task number.\n");
        return;
    }
    done[n - 1] = 1;
    printf("Task completed!\n");
}
