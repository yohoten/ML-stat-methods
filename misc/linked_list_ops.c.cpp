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
int   insertAt(Node *head, int pos, int value);
int   deleteAt(Node *head, int pos, int *value);
void  listNode(Node *head);
Node *findNodeFS(Node *head, int pos);
Node *findNodeByValue(Node *head, int value);
int   listLength(Node *head);
void  reverseList(Node *head);
void  freeList(Node *head);

/* ---------- 函数实现 ---------- */

/* 初始化带头结点的单链表 */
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

/* 获取链表尾节点；空链表时返回头结点 */
Node *get_tail(Node *head)
{
    if (!head) return NULL;

    Node *p = head;
    while (p->next) {
        p = p->next;
    }
    return p;
}

/* 在 tail 后插入新节点，并返回新的尾节点 */
Node *insertTail(Node *tail, int value)
{
    Node *newNode = (Node *)malloc(sizeof(Node));
    if (!newNode) {
        perror("malloc");
        exit(1);
    }

    newNode->data = value;
    newNode->next = NULL;

    if (tail) {
        tail->next = newNode;
    }

    return newNode;
}

/*
 * 在第 pos 个数据节点位置插入 value。
 * pos 从 1 开始，pos == 长度 + 1 表示尾插。
 * 成功返回 1，失败返回 0。
 */
int insertAt(Node *head, int pos, int value)
{
    if (!head || pos < 1) return 0;

    Node *prev = head;
    int i = 1;

    /* 找到第 pos-1 个节点；pos == 1 时 prev 就是头结点 */
    while (prev->next && i < pos) {
        prev = prev->next;
        i++;
    }

    /* pos 超过 长度 + 1，非法 */
    if (i < pos) return 0;

    Node *newNode = (Node *)malloc(sizeof(Node));
    if (!newNode) {
        perror("malloc");
        exit(1);
    }

    newNode->data = value;
    newNode->next = prev->next;
    prev->next = newNode;

    return 1;
}

/*
 * 删除第 pos 个数据节点。
 * 成功时通过 value 返回被删除的值，并返回 1；
 * 失败返回 0。
 */
int deleteAt(Node *head, int pos, int *value)
{
    if (!head || pos < 1) return 0;

    Node *prev = head;
    int i = 1;

    while (prev->next && i < pos) {
        prev = prev->next;
        i++;
    }

    if (i < pos || prev->next == NULL) {
        return 0;
    }

    Node *del = prev->next;
    if (value) {
        *value = del->data;
    }
    prev->next = del->next;
    free(del);

    return 1;
}

/* 打印链表数据，跳过头结点 */
void listNode(Node *head)
{
    if (!head) return;

    for (Node *p = head->next; p; p = p->next) {
        printf("%d ", p->data);
    }
    printf("\n");
}

/* 查找第 pos 个数据节点，pos 从 1 开始；失败返回 NULL */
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

/* 按值查找第一个匹配节点；失败返回 NULL */
Node *findNodeByValue(Node *head, int value)
{
    if (!head) return NULL;

    for (Node *p = head->next; p; p = p->next) {
        if (p->data == value) {
            return p;
        }
    }
    return NULL;
}

/* 返回数据节点个数，不包含头结点 */
int listLength(Node *head)
{
    if (!head) return 0;

    int count = 0;
    for (Node *p = head->next; p; p = p->next) {
        count++;
    }
    return count;
}

/* 反转链表数据节点，保留头结点 */
void reverseList(Node *head)
{
    if (!head || !head->next || !head->next->next) {
        return;
    }

    Node *prev = NULL;
    Node *cur = head->next;
    Node *next = NULL;

    while (cur) {
        next = cur->next;
        cur->next = prev;
        prev = cur;
        cur = next;
    }

    head->next = prev;
}

/* 释放整个链表，包括头结点 */
void freeList(Node *head)
{
    while (head) {
        Node *next = head->next;
        free(head);
        head = next;
    }
}

/* ---------- 主函数测试 ---------- */
int main(void)
{
    Node *list = initList();
    Node *tail = get_tail(list);

    /* 尾插构建链表 */
    tail = insertTail(tail, 10);
    tail = insertTail(tail, 20);
    tail = insertTail(tail, 30);
    tail = insertTail(tail, 40);
    tail = insertTail(tail, 50);
    tail = insertTail(tail, 60);
    tail = insertTail(tail, 70);

    printf("初始链表: ");
    listNode(list);

    /* 按位置查找 */
    Node *found = findNodeFS(list, 3);
    if (found) {
        printf("第 3 个节点: %d\n", found->data);
    } else {
        printf("第 3 个节点不存在\n");
    }

    /* 按值查找 */
    found = findNodeByValue(list, 40);
    if (found) {
        printf("值为 40 的节点存在\n");
    } else {
        printf("值为 40 的节点不存在\n");
    }

    /* 指定位置插入 */
    if (insertAt(list, 1, 5)) {
        printf("在第 1 个位置插入 5: ");
        listNode(list);
    }

    if (insertAt(list, 4, 25)) {
        printf("在第 4 个位置插入 25: ");
        listNode(list);
    }

    /* 删除节点 */
    int deletedValue = 0;
    if (deleteAt(list, 2, &deletedValue)) {
        printf("删除第 2 个节点，值为 %d: ", deletedValue);
        listNode(list);
    }

    if (deleteAt(list, 8, &deletedValue)) {
        printf("删除第 8 个节点，值为 %d: ", deletedValue);
        listNode(list);
    }

    printf("链表长度: %d\n", listLength(list));

    /* 反转链表 */
    reverseList(list);
    printf("反转后链表: ");
    listNode(list);

    freeList(list);
    return 0;
}
