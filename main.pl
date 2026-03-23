% Sistema de regitro de estudiantes
% Versión Prolog

:- dynamic student/4. %Tiene 4 argumentos
% student(ID, Nombre, HoraEntrada, HoraSalida)
% HoraSalida es 'null' si el estudiante aún no ha salido.

%Convertir HH:MM a minutos desde 00:00
time_to_int(Time, Mins) :-
    atom_string(Time, TimeStr),
    split_string(TimeStr, ":", "", [HStr , MStr]),
    number_string(H, HStr),
    number_string(M, MStr),
    Mins is H * 60 + M.

%Convertit minutos a HH:MM
int_to_time(Mins , Time) :-
    H is Mins // 60,
    M is Mins mod 60,
    format(atom(Time), "~`0t~d~2|:~`0t~d~2|", [H, M]).

%Leer líne por línea el archivo
read_students(Stream) :-
    read_line_to_string(Stream, Line),
   ( Line = end_of_file
   -> true 
    ; ( Line \= ""
      -> split_string(Line, ",", "", [ID, Name, CIn, COut]),
          time_to_int(CIn, CInInt),
          (COut = "" -> COutVal = 0 ; time_to_int(COut, COutVal)),
          assertz(student(ID, Name, CInInt, COutVal))
      ; true
       ),
       read_students(Stream)
    ).

%Carga los estudiantes del archivo a memoria
load_students(File) :-
    retractall(student(_,_,_,_)),
    open(File, read, Stream),
    read_students(Stream),
    close(Stream).

%Guarda los estudiantes en el archivo
save_students(File) :-
    open(File, write, Stream),
    forall(student(ID, Name, CIn, COut),
        write_student(Stream, ID, Name, CIn, COut)),
    close(Stream).

%Escribe un estudiante en el archivo
write_student(Stream, ID, Name, CIn, COut) :-
    int_to_time(CIn, CInTime),
    (COut = 0 -> COutStr = "" ; int_to_time(COut, COutStr)),
    format(Stream, "~w,~w,~w,~w~n", [ID, Name, CInTime, COutStr]).

%Registra la entrada de un estudiante
check_in :-
    write('Ingrese ID del estudiante: '), nl,
    read_line_to_string(user_input, ID),
    write('Ingrese nombre del estudiante: '), nl,
    read_line_to_string(user_input, Name),
    write('Ingrese la hora de entrada (HH:MM):'),
    read_line_to_string(user_input, Time),
    time_to_int(Time, TimeInt),
    assertz(student(ID, Name, TimeInt, 0)),
    save_students('University.txt'),
    write('Estudiante registrado correctamente.'), nl.

%Registra la salida de un estudiante
check_out :-
    write('Ingrese ID del estudiante: '), nl,
    read_line_to_string(user_input, ID),
    (student(ID, Name, CIn, 0)
    -> write('Ingrese la hora de salida (HH:MM):'), nl,
       read_line_to_string(user_input, Time),
      time_to_int(Time, TimeInt),
      retract(student(ID, Name, CIn, 0)),
      assertz(student(ID, Name,CIn, TimeInt)),
      save_students('University.txt'),
      write('Salida registrada correctamente.'), nl
    ; write('Error: Estudiante no encontrado o ya ha salido'), nl
    ).
%Busca un estudiante por ID
search_student :-
    write('Ingrese ID del estudiante'), nl,
    read_line_to_string(user_input, ID),
(   student(ID, Name, CIn, COut)
->     write('Estudiante encontrado:'), nl,
       write('ID: ') , write(ID), nl,
       write('Nombre: ') , write(Name), nl,
       int_to_time(CIn, CInTime),
       write('Hora de entrada:'), write(CInTime), nl,
       (COut = 0 
      -> write('Hora de salida: Aun dentro'), nl
      ; int_to_time(COut, COutTime),
          write('Hora de salida: '), write(COutTime), nl
      )
    ; write('Esudiante no encontrado'), nl
    ).

%Calcula el tiempo total que un estudiante ha estado dentro
calc_time :-
    write('Ingrese ID del estudiante'), nl,
    read_line_to_string(user_input, ID),
(  student(ID, _, CIn, COut)
-> (    COut = 0
    -> write('El estidante aun no ha salido'), nl
    ; Diff is COut - CIn,
      Hours is Diff // 60,
      Mins is Diff mod 60,
      write('Tiempo en la universidad: '),
      write(Hours), write(' horas y ' ), 
      write(Mins), write(' minutos. '), nl
    )
  ; write('Estudiante no encontrado'), nl
  ).

%Lista de todos los estudiantes registrados
list_students :-
    (    student(_, _, _, _)
    ->   write('Estudiantes registrados:'), nl,
         forall(student(ID, Name, CIn, COut),
               print_student(ID, Name, CIn, COut))
    ;    write('No hay estudiantes registrados'), nl
    ).

%Imprime la información de un estudiante
print_student(ID, Name, CIn, COut) :-
    int_to_time(CIn, CInTime),
    write('ID: '), write(ID), nl,
    write('Nombre: '), write(Name), nl,
    write('Hora de entrada: '), write(CInTime), nl,
    (   COut = 0
    -> write('Hora de salida: Aun dentro'), nl
    ;  int_to_time(COut, COutTime),
       write('Hora de salida: '), write(COutTime), nl
    ),
    write('-----------------------'), nl.

%Menu principal
menu :-
    nl,
    write(' Sistema de registro de estudiantes'), nl,
    write('1.Check-In'), nl,
    write('2.Check-Out'), nl,
    write('3.Buscar Estudiante'), nl,
    write('4. Calcular Tiempo'), nl,
    write('5. Listar Estudiantes'), nl,
    write('6. Salir'),nl,
    write('Seleccione una opcion: '), nl,
    read_line_to_string(user_input, OptionStr),
    number_string(Option, OptionStr),
    handle_option(Option).
    


%Maneja la opción seleccionada
handle_option(1) :- check_in, menu.
handle_option(2) :- check_out, menu.
handle_option(3) :- search_student, menu.
handle_option(4) :- calc_time, menu.
handle_option(5) :- list_students, menu.
handle_option(6) :- write('Saliendo...'), nl.
handle_option(_) :-
    write('Opción no valida. Intente de nuevo.'), nl, 
    menu.

%Punto de entrada
:- initialization(main).
main:-
  load_students('University.txt'),
  menu.
    
    
