#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    int data;
    struct Node *next;
} Node;

/* ---------- 函数声明 ---------- */
Node *initList(void);
Node *get_tail(Node *head);
Node *insertTail(Node *tail, int value);
void  listNode(Node *head);
Node *findNodeFS(Node *head, int pos);

/* ---------- 函数实现 ---------- */

/* 创建带头节点的空链表 */
Node *initList(void)
{
    Node *head = (Node *)malloc(sizeof(Node));
    if (!head) {
        perror("malloc");
        exit(1);
    }
    head->data = 0;
    head->next = NULL;
    return head;
}

/* 返回链表尾节点（若只有头节点，返回头节点） */
Node *get_tail(Node *head)
{
    if (!head) return NULL;
    Node *p = head;
    while (p->next) p = p->next;
    return p;
}

/* 在 tail 之后插入新节点，返回新的尾节点 */
Node *insertTail(Node *tail, int value)
{
    Node *newNode = (Node *)malloc(sizeof(Node));
    if (!newNode) {
        perror("malloc");
        exit(1);
    }
    newNode->data = value;
    newNode->next = NULL;

    if (tail) tail->next = newNode;
    return newNode;
}

/* 打印链表（跳过头节点） */
void listNode(Node *head)
{
    if (!head) return;
    for (Node *p = head->next; p; p = p->next)
        printf("%d ", p->data);
    printf("\n");
}

/* 从头开始找第 pos 个节点（1-based，不含头节点） */
Node *findNodeFS(Node *head, int pos)
{
    if (!head || pos < 1) return NULL;
    Node *p = head->next;
    int i = 1;
    while (p && i < pos) {
        p = p->next;
        i++;
    }
    return p;
}

/* ---------- 主函数 ---------- */
int main(void)
{
    Node *list = initList();
    Node *tail = get_tail(list);

    tail = insertTail(tail, 10);
    tail = insertTail(tail, 20);
    tail = insertTail(tail, 30);
    tail = insertTail(tail, 40);
    tail = insertTail(tail, 50);
    tail = insertTail(tail, 60);
    tail = insertTail(tail, 70);

    listNode(list);

    Node *found = findNodeFS(list, 3);
    if (found)
        printf("found: %d\n", found->data);
    else
        printf("not found\n");

    return 0;
}

