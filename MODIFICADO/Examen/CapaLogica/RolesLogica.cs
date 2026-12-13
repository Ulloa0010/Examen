
using Examen.CapaDatos;
using System;
using System.Collections.Generic;

namespace Examen.CapaLogica
{
    public class RolesLogica
    {
        private RolesDatos datos = new RolesDatos();

        public List<Rol> Listar()
        {
            return datos.Listar();
        }

        public void Insertar(string descripcion)
        {
            ValidarDescripcion(descripcion);

            datos.Insertar(descripcion.Trim());
        }

        public void Modificar(int idRol, string descripcion)
        {
            if (idRol <= 0)
                throw new Exception("El identificador del rol no es válido.");

            ValidarDescripcion(descripcion);

            datos.Modificar(idRol, descripcion.Trim());
        }

        public void Eliminar(int idRol)
        {
            if (idRol <= 0)
                throw new Exception("El identificador del rol no es válido.");

            datos.Eliminar(idRol);
        }

        private void ValidarDescripcion(string descripcion)
        {
            if (string.IsNullOrWhiteSpace(descripcion))
                throw new Exception("La descripción del rol es obligatoria.");

            if (descripcion.Trim().Length > 50)
                throw new Exception("La descripción no puede superar los 50 caracteres.");
        }
    }
}
