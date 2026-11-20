# CRC-23: `x^23 + x^5 + 1`

## Что сделано

Вариант 3 реализует последовательную схему CRC для порождающего полинома:

```text
G(x) = x^23 + x^5 + 1
```

Входной поток подаётся по одному биту за такт. При `valid_ = 1` схема 2
обновляет 23-битный регистр CRC. Сброс `rst_` устанавливает CRC в ноль.

## Файлы

- схема 2: [rtl/crc_scheme2.sv](rtl/crc_scheme2.sv);
- тестбенч: [sim/tb_crc_scheme2.sv](sim/tb_crc_scheme2.sv);
- проект Gowin EDA: [crc_task.gprj](crc_task.gprj);
- физические ограничения: [constr/pins.cst](constr/pins.cst);
- временные ограничения: [constr/clocks.sdc](constr/clocks.sdc).

Тестбенч содержит схему 1 в виде программного деления сообщения на полином.
После обработки каждого тестового сообщения результат схемы 2 сравнивается с
эталоном через `assert`.

## Запуск

```console
make -C crc_task lint-all
make -C crc_task format
make -C crc_task/sim sim
```

Входной тактовый сигнал имеет частоту 27 МГц. Для просмотра waveform:

```console
make -C crc_task/sim wave
```
