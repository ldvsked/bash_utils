#include <stdio.h>
#include <string.h>

typedef struct {
  int b;
  int e;
  int n;
  int s;
  int t;
} Flag;

int print_file(char* file_name, Flag flag, int* count_b, int* count_n,
               char* last);
int split_arguments(int argc, char** argv, Flag* flag, char** file_names,
                    int* file_names_count);
int files(char** file_names, int file_names_count, Flag flag);
int one_flag_arg_handling(char* str, Flag* flag);

int main(int argc, char** argv) {
  int flag_er = 0;
  if (argc == 1) {  // имя программы 1 аргументом и все
    printf("File name is necessary argument");
    flag_er = 1;
  } else {
    Flag flag = {0, 0, 0, 0, 0};
    char* files_names[50];
    int file_names_count = 0;

    flag_er =
        split_arguments(argc, argv, &flag, files_names, &file_names_count);
    // printf("success split\n");
    if (!flag_er) {
      flag_er = files(files_names, file_names_count, flag);
    }
  }

  return flag_er;
}

int print_file(char* file_name, Flag flag, int* count_b, int* count_n,
               char* last) {
  FILE* myfile = fopen(file_name, "r");
  int flag_er = 0;
  char ch;
  // char last = '\n';
  char last_last = 'p';
  int flag_cont = 0;
  if (myfile) {
    while ((ch = fgetc(myfile)) != EOF) {
      flag_cont = 0;
      if (flag.s && *last == '\n' && last_last == '\n' && ch == '\n') {
        flag_cont = 1;
      } else if (flag.b && *last == '\n' && ch != '\n') {
        printf("%6d\t", (*count_b)++);
      } else if (flag.n && !flag.b && *last == '\n') {
        printf("%6d\t", (*count_n)++);
      }

      if (!flag_cont && flag.e && ch == '\n') {
        printf("$\n");
      } else if (!flag_cont && flag.t && ch == '\t') {
        printf("^I");
      } else if (!flag_cont) {
        printf("%c", ch);
      }
      last_last = *last;
      *last = ch;
    }
  } else {
    flag_er = 1;
    printf("Can't find file, check file name and try again\n");
  }
  if (myfile) {
    fclose(myfile);
  }
  return flag_er;
}

int files(char** file_names, int file_names_count, Flag flag) {
  int flag_er = 0;
  if (file_names_count == 0) {
    printf("file name is necessary\n");
    flag_er = 1;
  }
  int count_b = 1;
  int count_n = 1;
  char last = '\n';
  int flag_open_file = 0;
  for (int i = 0; !flag_er && i < file_names_count; ++i) {
    flag_open_file = print_file(file_names[i], flag, &count_b, &count_n, &last);
  }
  flag_er = flag_open_file;
  return flag_er;
}

int split_arguments(int argc, char** argv, Flag* flag, char** file_names,
                    int* file_names_count) {
  int flag_er = 0;
  for (int i = 1; i < argc; i++) {
    // printf("bdsjbfj\n");
    if (argv[i][0] == '-') {
      // printf("-\n");
      flag_er = one_flag_arg_handling(argv[i], flag);
    } else {
      // printf("file_nama\n");
      file_names[(*file_names_count)++] = argv[i];
      // printf("cpy\n");
    }
  }
  if (flag_er) {
    printf("error\ncat [OPTION] [FILE]...\nFLAGS: -b/ -e/ -n/ -s/ -t\n");
  }
  return flag_er;
}

int one_flag_arg_handling(char* str, Flag* flag) {
  int flag_er = 0;
  char c = 0;
  if (strlen(str) == 1) {
    flag_er = 1;
  }
  for (size_t i = 1; !flag_er && i < strlen(str); ++i) {
    c = str[i];
    switch (c) {
      case 'b':
        flag->b = 1;
        break;
      case 'e':
        flag->e = 1;
        break;
      case 'n':
        flag->n = 1;
        break;
      case 's':
        flag->s = 1;
        break;
      case 't':
        flag->t = 1;
        break;
      default:
        flag_er = 1;
        break;
    }
  }
  return flag_er;
}