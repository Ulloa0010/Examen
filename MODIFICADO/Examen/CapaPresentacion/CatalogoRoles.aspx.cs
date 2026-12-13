
using Examen.CapaDatos;
using Examen.CapaLogica;
using System;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Examen.CapaPresentacion
{
    public partial class CatalogoRoles : System.Web.UI.Page
    {
        private RolesLogica logica = new RolesLogica();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IdUsuario"] == null)
            {
                Response.Redirect("Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!string.Equals(
                Convert.ToString(Session["Rol"]),
                "Administrador",
                StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("Inicio.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                CargarRoles();
            }
        }

        private void CargarRoles()
        {
            gvRoles.DataSource = logica.Listar();
            gvRoles.DataBind();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrEmpty(hfIdRol.Value))
                {
                    logica.Insertar(txtDescripcion.Text);
                    lblMensaje.Text = "Rol registrado correctamente.";
                }
                else
                {
                    logica.Modificar(
                        Convert.ToInt32(hfIdRol.Value),
                        txtDescripcion.Text);

                    lblMensaje.Text = "Rol modificado correctamente.";
                }

                LimpiarFormulario();
                CargarRoles();
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible guardar el rol. Verifica los datos e inténtalo nuevamente.";
            }
        }

        protected void gvRoles_SelectedIndexChanged(object sender, EventArgs e)
        {
            int idRol = Convert.ToInt32(
                gvRoles.SelectedDataKey.Value);

            txtDescripcion.Text =
                gvRoles.SelectedRow.Cells[1].Text;

            hfIdRol.Value = idRol.ToString();

            lblMensaje.Text = "Editando el rol seleccionado.";
            btnGuardar.Text = "Modificar";
        }

        protected void gvRoles_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            try
            {
                int idRol = Convert.ToInt32(
                    gvRoles.DataKeys[e.RowIndex].Value);

                logica.Eliminar(idRol);

                lblMensaje.Text = "Rol eliminado correctamente.";

                LimpiarFormulario();
                CargarRoles();
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible eliminar el rol. Puede estar siendo utilizado por otros registros.";
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
            lblMensaje.Text = "";
        }

        private void LimpiarFormulario()
        {
            hfIdRol.Value = "";
            txtDescripcion.Text = "";
            btnGuardar.Text = "Guardar";
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
