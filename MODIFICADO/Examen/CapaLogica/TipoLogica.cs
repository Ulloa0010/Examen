using Examen.CapaDatos;
using System;
using System.Collections.Generic;

namespace Examen.CapaLogica
{
    public class TiposLogica
    {
        private TiposDatos datos = new TiposDatos();

        public List<Tipo> Listar()
        {
            return datos.Listar();
        }

        public void Insertar(string descripcion)
        {
            ValidarDescripcion(descripcion);

            datos.Insertar(descripcion.Trim());
        }

        public void Modificar(int idTipo, string descripcion)
        {
            if (idTipo <= 0)
                throw new Exception("El tipo seleccionado no es válido.");

            ValidarDescripcion(descripcion);

            datos.Modificar(idTipo, descripcion.Trim());
        }

        public void Eliminar(int idTipo)
        {
            if (idTipo <= 0)
                throw new Exception("El tipo seleccionado no es válido.");

            datos.Eliminar(idTipo);
        }

        private void ValidarDescripcion(string descripcion)
        {
            if (string.IsNullOrWhiteSpace(descripcion))
                throw new Exception("La descripción es obligatoria.");

            if (descripcion.Trim().Length > 50)
                throw new Exception("La descripción no puede superar los 50 caracteres.");
        }
    }
}
