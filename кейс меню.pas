program IntegralCalculator;

uses
  crt, System;

var
  a, b, step, res, ress: real;
  est_a_b, est_step, est_res, est_ress: boolean;

function proverka_predelov(est: boolean): boolean;
begin
  if not est then
  begin
    writeln('Сначала введите пределы (пункт 1)!');
    proverka_predelov := false;
  end
  else
    proverka_predelov := true;
end;

function proverka_shaga(est: boolean): boolean;
begin
  if not est then
  begin
    writeln('Сначала введите шаг (пункт 2)!');
    proverka_shaga := false;
  end
  else
    proverka_shaga := true;
end;

function proverka_rascheta(est_res, est_ress: boolean): boolean;
begin
  if (not est_res) or (not est_ress) then
  begin
    writeln('Сначала выполните пункты 4 и 5!');
    proverka_rascheta := false;
  end
  else
    proverka_rascheta := true;
end;

procedure pauza;
begin
  Console.ReadKey(true);
end;

function f(x: real): real;
begin
  f := x * x * x - 2 * x * x + 2 * x + 10;
end;

function koren(a, b, step: real): real;
var
  x, best_x, best_f: real;
begin
  best_x := a;
  best_f := abs(f(a));
  x := a;
  while x <= b do
  begin
    if abs(f(x)) < best_f then
    begin
      best_f := abs(f(x));
      best_x := x;
    end;
    x := x + step;
  end;
  koren := best_x;
end;

function metod(a, b, step: real): real;
var
  summ, x: real;
begin
  if (step <= 0) or (a >= b) or (step >= (b - a)) then
    metod := 0
  else
  begin
    summ := f(a) / 2.0;
    x := a + step;
    
    while x < b do
    begin
      summ := summ + f(x);
      x := x + step;
    end;
    
    summ := summ + f(b) / 2.0;
    
    metod := step * summ;
  end;
end;

function integral(a, b: real): real;
var
  intb, inta: real;
begin
  intb := (b * b * b * b / 4.0 - 2.0 * b * b * b / 3.0 + b * b + 10.0 * b);
  inta := (a * a * a * a / 4.0 - 2.0 * a * a * a / 3.0 + a * a + 10.0 * a);
  integral := intb - inta;
end;

function menu: integer;
const
  items: array[1..7] of string = (
    '1. Введите a и b',
    '2. Введите шаг интегрирования',
    '3. Информация о функции и корне',
    '4. Метод трапеций',
    '5. Вывод точного значения',
    '6. Погрешность',
    '7. Выйти из программы'
  );
var
  selected, prev_selected, i: integer;
  key: ConsoleKeyInfo;
  done: boolean;
begin
  selected := 1;
  done := false;
  Console.CursorVisible := false;
  ClrScr;
  
  for i := 1 to 7 do
  begin
    GotoXY(1, i);
    if i = selected then
      write(' -> ', items[i])
    else
      write('    ', items[i]);
  end;
  
  while not done do
  begin
    key := Console.ReadKey(true);
    prev_selected := selected;
    
    if key.Key = ConsoleKey.UpArrow then
    begin
      dec(selected);
      if selected < 1 then selected := 7;
    end
    else if key.Key = ConsoleKey.DownArrow then
    begin
      inc(selected);
      if selected > 7 then selected := 1;
    end
    else if key.Key = ConsoleKey.Enter then
    begin
      Console.CursorVisible := true;
      menu := selected;
      done := true;
    end;
    
    if (not done) and (prev_selected <> selected) then
    begin
      GotoXY(1, prev_selected);
      write('    ');
      GotoXY(1, selected);
      write(' -> ');
    end;
  end;
end;

var
  n: integer;
  input_str: string;
  code: integer;
  abs_err, otn_err: real;
  running: boolean;
begin
  est_a_b := false;
  est_step := false;
  est_res := false;
  est_ress := false;
  res := 0;
  ress := 0;
  running := true;
  
  while running do
  begin
    n := menu();
    ClrScr;
    
    case n of
      1:
      begin
        write('Введите a: ');
        readln(input_str);
        Val(input_str, a, code);
        if code <> 0 then
          writeln('Ошибка ввода a!')
        else
        begin
          write('Введите b: ');
          readln(input_str);
          Val(input_str, b, code);
          if code <> 0 then
            writeln('Ошибка ввода b!')
          else if a >= b then
            writeln('a должно быть меньше b!')
          else
          begin
            est_a_b := true;
            est_res := false;
            est_ress := false;
            writeln('Пределы: [', a:0:3, ' ; ', b:0:3, ']');
          end;
        end;
       end;
      
      2:
      begin
        write('Введите шаг: ');
        readln(input_str);
        Val(input_str, step, code);
        if (code <> 0) or (step <= 0) then
          writeln('Ошибка: шаг должен быть положительным числом!')
        else if step < 0.000001 then
          writeln('Ошибка: слишком маленький шаг! Минимум 0.000001.')
        else
        begin
          est_step := true;
          est_res := false;
          writeln('Шаг: ', step:0:6);
        end;
      end;
      
      3:
      begin
        writeln('f(x) = x^3 - 2x^2 + 2x + 10');
        writeln('корень: ', koren(-2, -1, 0.001):0:6);
      end;
      
      4:
      begin
        if proverka_predelov(est_a_b) and proverka_shaga(est_step) then
        begin
          if step >= (b - a) then
          begin
            writeln('Ошибка: шаг (', step:0:4, ') больше отрезка (',
                    (b - a):0:4, ')!');
            writeln('Уменьшите шаг (п.2).');
          end
          else
          begin
            res := metod(a, b, step);
            est_res := true;
            writeln('результат: ', res:0:6);
          end;
        end;
      end;
      
      5:
      begin
        if proverka_predelov(est_a_b) then
        begin
          ress := integral(a, b);
          est_ress := true;
          writeln('результат: ', ress:0:6);
        end;
      end;
      
      6:
      begin
        if proverka_rascheta(est_res, est_ress) then
        begin
          if ress = 0 then
            writeln('integral = 0, относительная погрешность ',
                    'не определена')
          else
          begin
            abs_err := abs(res - ress);
            writeln('абсолютная погрешность: ', abs_err:0:6);
            otn_err := abs((res - ress) / ress) * 100.0;
            writeln('относительная погрешность: ', otn_err:0:8, ' %');
            writeln('Приблизительное значение: ', res:0:6);
            writeln('Точное значение: ', ress:0:6);
          end;
        end;
      end;
      
      7:
      begin
        writeln('Выход...');
        running := false;
      end;
    end;
    
    if running then
    begin
      writeln;
      write('Нажмите любую клавишу...');
      pauza;
    end;
  end;
end.
