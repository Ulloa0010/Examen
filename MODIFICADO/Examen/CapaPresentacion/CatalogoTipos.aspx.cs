using Examen.CapaDatos;
using Examen.CapaLogica;
using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Examen.CapaPresentacion
{
    public partial class CatalogoTipos : System.Web.UI.Page
    {
        private TiposLogica logica = new TiposLogica();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IdUsuario"] == null ||
                Session["Rol"] == null ||
                Session["Rol"].ToString() != "Administrador")
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                CargarTipos();
            }
        }

        private void CargarTipos()
        {
            gvTipos.DataSource = logica.Listar();
            gvTipos.DataBind();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtDescripcion.Text))
                {
                    lblMensaje.Text = "Ingrese la descripción del tipo.";
                    return;
                }

                if (string.IsNullOrWhiteSpace(hfIdTipo.Value))
                {
                    logica.Insertar(txtDescripcion.Text);
                    lblMensaje.Text = "Tipo registrado correctamente.";
                }
                else
                {
                    logica.Modificar(
                        Convert.ToInt32(hfIdTipo.Value),
                        txtDescripcion.Text
                    );

                    lblMensaje.Text = "Tipo modificado correctamente.";
                }

                LimpiarFormulario();
                CargarTipos();
            }
            catch (Exception)
            {
                lblMensaje.Text = "No fue posible guardar el tipo. Verifique los datos.";
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
            lblMensaje.Text = "";
        }

        private void LimpiarFormulario()
        {
            hfIdTipo.Value = "";
            txtDescripcion.Text = "";
            gvTipos.SelectedIndex = -1;
        }

        protected void gvTipos_SelectedIndexChanged(object sender, EventArgs e)
        {
            int idTipo = Convert.ToInt32(
                gvTipos.SelectedDataKey.Value
            );

            Tipo tipo = logica.Listar().Find(
                t => t.IdTipo == idTipo
            );

            if (tipo != null)
            {
                hfIdTipo.Value = tipo.IdTipo.ToString();
                txtDescripcion.Text = tipo.Descripcion;
                lblMensaje.Text = "Modificando el tipo seleccionado.";
            }
        }

        protected void gvTipos_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            try
            {
                int idTipo = Convert.ToInt32(
                    gvTipos.DataKeys[e.RowIndex].Value
                );

                logica.Eliminar(idTipo);

                lblMensaje.Text = "Tipo eliminado correctamente.";

                LimpiarFormulario();
                CargarTipos();
            }
            catch (Exception)
            {
                lblMensaje.Text = "No fue posible eliminar el tipo. Puede estar relacionado con otros registros.";
            }
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx");
        }
    }
}
