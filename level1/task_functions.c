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
