--Creacion de las tablas
create table inscripciones(
Id_inscripcion serial primary key,
Id_estudiante int4,
foreign key (Id_estudiante)
references estudiantes(Id_estudiante),
Id_curso int4,
foreign key (Id_curso)
references cursos(Id_curso),
Fecha_inscripcion date,
Calificacion_final decimal
);
create table cursos (
Id_curso serial primary key,
Nombre varchar(255),
Creditos smallint,
Semestre smallint,
Id_docente int4,
foreign key (Id_docente)
references docentes(Id_docente)
);
create table estudiantes(
Id_estudiante serial primary key,
Nombre_completo varchar(255) not null,
Email varchar(255) not null,
Genero varchar(20) check (Genero in ('Masculino','Femenino','Otro')),
Cedula varchar(10) not null unique,
Carrera varchar(100),
Fecha_nacimiento date,
Fecha_ingreso date
); 
create table docentes (
Id_docente serial primary key,
Nombre_completo varchar(255) not null,
Email_institucional varchar(255),
Facultad varchar(255),
Anos_Experiencia smallint
)

-- Poblacion de las tablas (Y correciones a tablas)
insert into estudiantes (Nombre_completo, Email, Genero, Cedula, Fecha_nacimiento, Fecha_ingreso)
values
('Juan José Varela Zorrilla', 'juanvarela@gmail.com', 'Masculino', '1140918021', '2008-03-02', '2026-02-02'),
('María Fernanda Gómez Ruiz', 'maria.gomez@gmail.com', 'Femenino', '1023456789', '2000-07-15', '2026-02-03'),
('Carlos Andrés Martínez López', 'carlos.martinez@gmail.com', 'Masculino', '1034567890', '1998-11-22', '2026-02-04'),
('Laura Sofía Rodríguez Pérez', 'laura.rodriguez@gmail.com', 'Femenino', '1045678901', '2002-05-10', '2026-02-05'),
('David Alejandro Torres Castro', 'david.torres@gmail.com', 'Masculino', '1056789012', '2001-09-30', '2026-02-06')

UPDATE estudiantes
SET Carrera = 'Ingenieria civil'
WHERE Id_estudiante = 5;

ALTER TABLE estudiantes
ADD CONSTRAINT uq_estudiantes_email UNIQUE (Email);

insert into docentes (Nombre_completo, Email_institucional, Facultad, Anos_experiencia)
values
('Carlos Alberto Mendoza', 'cmendoza@universidad.edu.co', 'Ingeniería', 12),
('Ana María Restrepo', 'arestrepo@universidad.edu.co', 'Ciencias Económicas', 8),
('Luis Fernando Ramírez', 'lramirez@universidad.edu.co', 'Matemáticas', 15)

ALTER TABLE docentes
ALTER COLUMN Email_institucional SET NOT NULL;

ALTER TABLE docentes
ADD CONSTRAINT uq_docentes_email UNIQUE (Email_institucional);

insert into cursos (Nombre, Creditos, Semestre, Id_docente)
values
('Programación Orientada a Objetos', 4, 2, 1),
('Cálculo Diferencial', 3, 1, 3),
('Álgebra Lineal', 3, 2, 3),
('Microeconomía', 3, 3, 2)

insert into inscripciones (Id_estudiante, id_curso, fecha_inscripcion, calificacion_final)
values 
(2, 1, '2026-02-11', 3.8),
(2, 3, '2026-02-11', 4.0),
(3, 2, '2026-02-12', 4.7),
(3, 4, '2026-02-12', 4.4),
(4, 1, '2026-02-13', 3.5),
(4, 4, '2026-02-13', 3.9),
(5, 2, '2026-02-14', 4.8),
(5, 3, '2026-02-14', 4.6)

select * from inscripciones

update inscripciones
set id_estudiante = 1
where id_inscripcion = 1

-- Consultas
-- Consulta de estudiantes con sus incripciones y cursos
select 
 e.nombre_completo "Nombre Estudiante",
 c.nombre "Curso", 
 i.fecha_inscripcion "Fecha de inscripcion",
 i.calificacion_final "Calificacion final"
from estudiantes e
inner join inscripciones i on e.id_estudiante = i.id_estudiante
inner join cursos c on i.id_curso = c.id_curso ;
-- Consulta de cursos dictados por docentes con mas de 5 años de experiencia
select
	c.nombre "Curso",
	d.nombre_completo "Docente",
	d.anos_experiencia "Años de experiencia"
from cursos c
inner join docentes d on c.id_docente = d.id_docente
where d.anos_experiencia > 5;
--Consulta del promedio por curso
select 
	c.nombre "Curso",
	AVG(i.calificacion_final) "Promedio del curso"
from cursos c
inner join inscripciones i on c.id_curso = i.id_curso
group by c.nombre;

--Consulta de estudiantes inscritos a mas de un curso
select 
	e.nombre_completo "Nombre",
	count(*) "Cantidad de cursos"
from estudiantes e
inner join inscripciones i on e.id_estudiante = i.id_estudiante
group by e.nombre_completo
having count(*) > 1;
--Subconsultas
--Estudiantes cuyas calificaciones superen el promedio del curso
SELECT
    e.nombre_completo,
    AVG(i.calificacion_final) AS promedio_estudiante
FROM estudiantes e
INNER JOIN inscripciones i
    ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante, e.nombre_completo
having avg(i.calificacion_final) > (SELECT AVG(calificacion_final) FROM inscripciones);
--Cursos con estudiantes en semestres superiores al 2
select distinct e.carrera
from estudiantes e
where e.id_estudiante in (
select i.id_estudiante
from inscripciones i 
inner join cursos c on i.id_curso = c.id_curso
where c.semestre >= 2
);
--Indicadores
--Round
select round(avg(calificacion_final),1) "Promedio General"
from inscripciones;
--Sum
select sum(creditos) "Total Creditos"
from cursos;
--Max
select max(calificacion_final) "Nota Maxima"
from inscripciones;
--Min
select min(calificacion_final) "Nota Minima"
from inscripciones
--Count
select count(*) "Total Inscripciones"
from inscripciones
--Vista
--Creacion de una vista
create view vista_historial_academico as
select
e.nombre_completo "Estudiante",
c.nombre "Curso",
d.nombre_completo "Docente",
c.semestre,
i.calificacion_final "Calificacion final"
from estudiantes e
inner join inscripciones i  on e.id_estudiante = i.id_estudiante
inner join cursos c on i.id_curso = c.id_curso
inner join docentes d on c.id_docente = d.id_docente;
--Comprobacion de la creacion de la vista
select * from vista_historial_academico;
--Control de acceso
--Creacion del rol
CREATE ROLE revisor_academico;
--Darle el permiso de ver al rol
grant select on vista_historial_academico to revisor_academico;
--Revocar permisos al rol
revoke insert, update, delete on inscripciones from revisor_academico
--Simulacion de una transaccion
BEGIN;

UPDATE inscripciones
SET calificacion_final = 4.8
WHERE id_inscripcion = 1;

SAVEPOINT punto1;

UPDATE inscripciones
SET calificacion_final = 2.0
WHERE id_inscripcion = 2;

ROLLBACK TO SAVEPOINT punto1;

COMMIT;

select * from inscripciones


