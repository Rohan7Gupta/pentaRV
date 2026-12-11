// A small program to check PentaRV end to end: function calls, loops,
// branches, loads/stores of every width and the stack.
// main() returns 0 if every result is correct, otherwise the number of the
// first check that failed. Inputs are read through volatile variables so the
// compiler cannot work the answers out at compile time: everything runs on
// the processor.

typedef unsigned int  u32;
typedef unsigned char u8;

static u32 fib(u32 n) {                    // iterative Fibonacci
    u32 a = 0, b = 1;
    while (n--) { u32 t = a + b; a = b; b = t; }
    return a;
}

static u32 fib_rec(u32 n) {                // recursive: exercises the stack
    return n < 2 ? n : fib_rec(n - 1) + fib_rec(n - 2);
}

static void bubble_sort(int *v, int n) {
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (v[j] > v[j + 1]) { int t = v[j]; v[j] = v[j + 1]; v[j + 1] = t; }
}

static int  data[10] = { 42, -7, 19, 0, 88, -100, 3, 3, 57, -1 };
static const int sorted[10] = { -100, -7, -1, 0, 3, 3, 19, 42, 57, 88 };
static volatile u8 bytes[8] = { 0x10, 0x80, 0xFF, 0x01, 0x7F, 0x00, 0xAB, 0xCD };

static volatile u32 n10 = 10, n30 = 30, n12 = 12;

int main(void) {
    if (fib(n10) != 55)           return 1;
    if (fib(n30) != 832040)       return 2;
    if (fib_rec(n12) != 144)      return 3;

    bubble_sort(data, 10);
    for (int i = 0; i < 10; i++)
        if (data[i] != sorted[i]) return 4;

    u32 sum = 0;                              // unsigned byte loads
    for (int i = 0; i < 8; i++) sum += bytes[i];
    if (sum != 0x10 + 0x80 + 0xFF + 0x01 + 0x7F + 0x00 + 0xAB + 0xCD) return 5;

    signed char s = (signed char)bytes[1];    // signed byte load: 0x80 = -128
    if (s != -128)                return 6;

    volatile short h[2];                       // halfword stores and loads
    h[0] = -2; h[1] = 0x1234;
    if (h[0] != -2 || h[1] != 0x1234) return 7;

    return 0;
}
