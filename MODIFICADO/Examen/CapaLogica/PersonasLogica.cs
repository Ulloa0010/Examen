using Examen.CapaDatos;
using System;
using System.Collections.Generic;

namespace Examen.CapaLogica
{
    public class PersonasLogica
    {
        private PersonasDatos datos = new PersonasDatos();

        public List<Persona> Listar()
        {
            return datos.Listar();
        }

        public void Insertar(Persona persona)
        {
            ValidarPersona(persona);

            persona.Cedula = persona.Cedula.Trim();
            persona.Nombre = persona.Nombre.Trim();
            persona.Telefono = string.IsNullOrWhiteSpace(persona.Telefono)
                ? null
                : persona.Telefono.Trim();

            datos.Insertar(persona);
        }

        public void Modificar(Persona persona)
        {
            if (persona.IdPersona <= 0)
                throw new Exception("La persona seleccionada no es válida.");

            ValidarPersona(persona);

            persona.Cedula = persona.Cedula.Trim();
            persona.Nombre = persona.Nombre.Trim();
            persona.Telefono = string.IsNullOrWhiteSpace(persona.Telefono)
                ? null
                : persona.Telefono.Trim();

            datos.Modificar(persona);
        }

        public void Eliminar(int idPersona)
        {
            if (idPersona <= 0)
                throw new Exception("La persona seleccionada no es válida.");

            datos.Eliminar(idPersona);
        }

        private void ValidarPersona(Persona persona)
        {
            if (persona == null)
                throw new Exception("Los datos de la persona son obligatorios.");

            if (string.IsNullOrWhiteSpace(persona.Cedula))
                throw new Exception("La cédula es obligatoria.");

            if (persona.Cedula.Trim().Length > 20)
                throw new Exception("La cédula no puede superar los 20 caracteres.");

            if (string.IsNullOrWhiteSpace(persona.Nombre))
                throw new Exception("El nombre es obligatorio.");

            if (persona.Nombre.Trim().Length > 100)
                throw new Exception("El nombre no puede superar los 100 caracteres.");

            if (persona.Telefono != null &&
                persona.Telefono.Trim().Length > 20)
                throw new Exception("El teléfono no puede superar los 20 caracteres.");

            if (persona.IdTipo <= 0)
                throw new Exception("Debe seleccionar un tipo de persona.");
        }
    }
}
