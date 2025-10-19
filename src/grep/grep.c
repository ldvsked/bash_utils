#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
  int e;
  int i;
  int v;
  int c;
  int l;
  int n;
  int h;
  int s;
  int o;
  int f;
} Flag;

int split_arguments(int argc, char** argv, char** patterns, int* pattern_count,
                    int* count_files, char** file_names, Flag* flag,
                    int* use_flag);
// int only_find_lines(int count_files, char** file_names, char* pattern);
int find_lines(int count_files, char** file_names, char** patterns,
               int pattern_count, Flag* flag, int* flag_open_file);
int find_lines_in_one_file(char* file_name, regex_t* regex, int pattern_count,
                           int need_print_fn, int* countm, Flag* flag,
                           int* flag_open_file);
int opt_proc(char* opt, int* i, Flag* flag, int argc, char** argv,
             char** patterns, int* pattern_count, int use_flag);
int e_proc(int use_flag, Flag* flag, int* i, int argc, char** argv,
           char** patterns, int* pattern_count);
int i_proc(int use_flag, Flag* flag, int* i);
int c_proc(int use_flag, Flag* flag, int* i);
int n_proc(int use_flag, Flag* flag, int* i);
int v_proc(int use_flag, Flag* flag, int* i);
int l_proc(int use_flag, Flag* flag, int* i);
int h_proc(int use_flag, Flag* flag, int* i);
int s_proc(int use_flag, Flag* flag, int* i);
int f_proc(int use_flag, Flag* flag, int* i, int argc, char** argv,
           char** patterns, int* pattern_count);
int o_proc(int use_flag, Flag* flag, int* i);
int getline_proc(FILE* myfile, char* file_name, regex_t* regex,
                 int pattern_count, int need_print_fn, int* count,
                 Flag* flag_opt);

int main(int argc, char** argv) {
  int flag_er = 0;
  int use_flag = 0;
  char* patterns[100];
  int pattern_count = 0;
  int count_files = 0;
  char* file_names[100];
  Flag flag = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0};
  int flag_open_file = 0;

  flag_er = split_arguments(argc, argv, patterns, &pattern_count, &count_files,
                            file_names, &flag, &use_flag);

  if (!flag_er) {
    flag_er = find_lines(count_files, file_names, patterns, pattern_count,
                         &flag, &flag_open_file);
  }
  if (flag.f) {
    for (int i = 0; i < pattern_count; ++i) {
      if (patterns[i]) {
        free(patterns[i]);
      }
    }
  }
  if (!flag_er) {
    flag_er = flag_open_file;
  }
  return flag_er;
}

int find_lines(int count_files, char** file_names, char** patterns,
               int pattern_count, Flag* flag, int* flag_open_file) {
  int flag_er = 0;
  regex_t regex[pattern_count];
  int need_print_fn = 0;

  for (int i = 0; !flag_er && i < pattern_count; ++i) {
    // printf("regex: %d\n", i);
    if (flag->i == 1) {
      flag_er = regcomp(&regex[i], patterns[i], REG_EXTENDED | REG_ICASE);
    } else {
      flag_er = regcomp(&regex[i], patterns[i], REG_EXTENDED);
    }

    if (flag_er) {
      printf("Regex compilation error\n");
      for (int j = 0; j <= i; j++) {
        regfree(&regex[j]);
      }
    }
  }

  if (count_files > 1) {
    need_print_fn = 1;
  }
  // printf("no error in find_lines\n");
  int count = 0;
  for (int i = 0; !flag_er && i < count_files; ++i) {
    count = 0;
    flag_er =
        find_lines_in_one_file(file_names[i], regex, pattern_count,
                               need_print_fn, &count, flag, flag_open_file);
    if (flag->c) {
      printf("%d\n", count);
    }
  }

  for (int i = 0; !flag_er && i < pattern_count; ++i) {
    regfree(&regex[i]);
  }
  return flag_er;
}

int find_lines_in_one_file(char* file_name, regex_t* regex, int pattern_count,
                           int need_print_fn, int* count, Flag* flag_opt,
                           int* flag_open_file) {
  int flag_er = 0;
  FILE* myfile;
  myfile = fopen(file_name, "r");
  if (myfile) {
    flag_er = getline_proc(myfile, file_name, regex, pattern_count,
                           need_print_fn, count, flag_opt);
  } else {
    if (!flag_opt->s) {
      printf("No such file or directory\n");
    }
    *flag_open_file = 2;
  }
  if (myfile) {
    fclose(myfile);
  }
  return flag_er;
}

int getline_proc(FILE* myfile, char* file_name, regex_t* regex,
                 int pattern_count, int need_print_fn, int* count,
                 Flag* flag_opt) {
  int flag_er = 0;
  char* line = NULL;
  size_t len = 0;
  int count_line = 0;
  int file_name_for_l = 0;
  while (getline(&line, &len, myfile) != -1) {
    int flag = 0;
    ++count_line;
    for (int i = 0; !flag_opt->o && !flag && i < pattern_count; i++) {
      if (regexec(&regex[i], line, 0, NULL, 0) == 0) {
        flag = 1;
        file_name_for_l = 1;
        (*count)++;  // количество совпадающих строк
      }
    }

    if (flag_opt->o) {
      char* pos = line;
      regmatch_t match;
      int flag_break = 0;
      while (!flag_break && regexec(&regex[0], pos, 1, &match, 0) == 0 &&
             match.rm_so != -1) {
        if (need_print_fn) printf("%s:", file_name);
        printf("%.*s\n", (int)(match.rm_eo - match.rm_so), pos + match.rm_so);
        pos += match.rm_eo;  // ВАЖНО: двигаемся вперед!
        if (*pos == '\0') flag_break = 1;
      }
    }

    if ((flag && !(flag_opt->v)) || (!flag && flag_opt->v)) {
      if (!flag_opt->l && !flag_opt->c && need_print_fn && !flag_opt->h) {
        printf("%s:", file_name);
      }
      if (flag_opt->n) {
        printf("%d:", count_line);
      }
      if (!flag_opt->l && !flag_opt->c && !flag_opt->o) {
        printf("%s", line);
      }
    }
  }
  if (flag_opt->c && need_print_fn) {
    printf("%s:", file_name);
  }
  if (flag_opt->l && file_name_for_l) {
    printf("%s\n", file_name);
  }
  free(line);
  return flag_er;
}

int split_arguments(int argc, char** argv, char** patterns, int* pattern_count,
                    int* count_files, char** file_names, Flag* flag,
                    int* use_flag) {
  int flag_er = 0;
  if (argc < 3) {  // имя программа всегда идет первым аргументом
    flag_er = 1;
    printf("You don't have enough arguments\n");
  }

  for (int i = 1; !flag_er && i < argc;) {
    // printf("i: %d\n", i);
    if (argv[i][0] == '-') {
      flag_er = opt_proc(argv[i], &i, flag, argc, argv, patterns, pattern_count,
                         *use_flag);
      *use_flag = 1;
    } else if (*pattern_count == 0) {
      patterns[(*pattern_count)++] = argv[i++];
    } else {
      file_names[(*count_files)++] = argv[i++];
    }
  }

  if (!flag_er && !(*count_files)) {
    flag_er = 1;
    printf("You didn't text any file's name\n");
  }
  return flag_er;
}

int opt_proc(char* opt, int* i, Flag* flag, int argc, char** argv,
             char** patterns, int* pattern_count, int use_flag) {
  int flag_er = 0;
  if (strlen(opt) != 2) {
    flag_er = 1;
    printf("Incorrect flag\n");
  } else {
    char ch = opt[1];
    // printf("%s\n", opt);
    switch (ch) {
      case 'e':
        flag_er =
            e_proc(use_flag, flag, i, argc, argv, patterns, pattern_count);
        break;
      case 'i':
        flag_er = i_proc(use_flag, flag, i);
        break;
      case 'c':
        flag_er = c_proc(use_flag, flag, i);
        break;
      case 'n':
        flag_er = n_proc(use_flag, flag, i);
        break;
      case 'v':
        flag_er = v_proc(use_flag, flag, i);
        break;
      case 'l':
        flag_er = l_proc(use_flag, flag, i);
        break;
      case 'h':
        flag_er = h_proc(use_flag, flag, i);
        break;
      case 's':
        flag_er = s_proc(use_flag, flag, i);
        break;
      case 'f':
        flag_er =
            f_proc(use_flag, flag, i, argc, argv, patterns, pattern_count);
        break;
      case 'o':
        flag_er = o_proc(use_flag, flag, i);
        break;
      default:
        flag_er = 1;
        printf("Incorrect option\n");
        break;
    }
  }
  return flag_er;
}

int o_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->o)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->o = 1;
  (*i)++;
  return flag_er;
}

int f_proc(int use_flag, Flag* flag, int* i, int argc, char** argv,
           char** patterns, int* pattern_count) {
  int flag_er = 0;
  if (use_flag) {
    flag_er = 1;
    printf("You can only use one type of flag and one time -f flag\n");
  }
  flag->f = 1;
  if (!flag_er && (*i) == argc - 2) {  // нет ни паттерна ни имени файла
    flag_er = 1;
    printf("Need more arguments\n");
  } else if (!flag_er) {
    FILE* pattern_file = fopen(argv[++(*i)], "r");
    if (pattern_file) {
      size_t len = 0;
      char* line = NULL;
      while (getline(&line, &len, pattern_file) != -1) {
        line[strcspn(line, "\n")] = '\0';
        patterns[(*pattern_count)++] = strdup(line);
      }
      free(line);
      fclose(pattern_file);
    } else {
      printf("No such file for pattern\n");
      flag_er = 2;
    }
    (*i)++;
  }
  return flag_er;
}

int s_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->s)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->s = 1;
  (*i)++;
  return flag_er;
}

int h_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->h)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->h = 1;
  (*i)++;
  return flag_er;
}

int l_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->l)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->l = 1;
  (*i)++;
  return flag_er;
}

int v_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->v)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->v = 1;
  (*i)++;
  return flag_er;
}

int n_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->n)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->n = 1;
  (*i)++;
  return flag_er;
}

int i_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->i)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->i = 1;
  (*i)++;
  return flag_er;
}

int c_proc(int use_flag, Flag* flag, int* i) {
  int flag_er = 0;
  if (use_flag && !(flag->c)) {
    printf("You can only use one type of flag\n");
    flag_er = 1;
  }
  flag->c = 1;
  (*i)++;
  return flag_er;
}

int e_proc(int use_flag, Flag* flag, int* i, int argc, char** argv,
           char** patterns, int* pattern_count) {
  int flag_er = 0;
  if (use_flag && !(flag->e)) {
    flag_er = 1;
    printf("You can only use one type of flag\n");
  }
  flag->e = 1;
  if (!flag_er && (*i) == argc - 2) {  // нет ни паттерна ни имени файла
    flag_er = 1;
    printf("Need more arguments\n");
  } else {
    patterns[(*pattern_count)++] = argv[++(*i)];
    (*i)++;
  }
  return flag_er;
}
