
using Examen.CapaDatos;
using Examen.CapaLogica;
using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Examen.CapaPresentacion
{
    public partial class CatalogoPersonas : System.Web.UI.Page
    {
        private PersonasLogica logica = new PersonasLogica();
        private TiposLogica tiposLogica = new TiposLogica();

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
                CargarPersonas();
            }
        }

        private void CargarTipos()
        {
            ddlTipo.DataSource = tiposLogica.Listar();
            ddlTipo.DataTextField = "Descripcion";
            ddlTipo.DataValueField = "IdTipo";
            ddlTipo.DataBind();

            ddlTipo.Items.Insert(
                0,
                new ListItem("Seleccione un tipo", "")
            );
        }

        private void CargarPersonas()
        {
            gvPersonas.DataSource = logica.Listar();
            gvPersonas.DataBind();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtCedula.Text))
                {
                    lblMensaje.Text = "La cédula es obligatoria.";
                    return;
                }

                if (string.IsNullOrWhiteSpace(txtNombre.Text))
                {
                    lblMensaje.Text = "El nombre es obligatorio.";
                    return;
                }

                if (string.IsNullOrWhiteSpace(ddlTipo.SelectedValue))
                {
                    lblMensaje.Text = "Seleccione un tipo de persona.";
                    return;
                }

                Persona persona = new Persona
                {
                    Cedula = txtCedula.Text,
                    Nombre = txtNombre.Text,
                    Telefono = txtTelefono.Text,
                    IdTipo = Convert.ToInt32(ddlTipo.SelectedValue)
                };

                if (string.IsNullOrWhiteSpace(hfIdPersona.Value))
                {
                    logica.Insertar(persona);
                    lblMensaje.Text = "Persona registrada correctamente.";
                }
                else
                {
                    persona.IdPersona = Convert.ToInt32(hfIdPersona.Value);

                    logica.Modificar(persona);
                    lblMensaje.Text = "Persona modificada correctamente.";
                }

                LimpiarFormulario();
                CargarPersonas();
            }
            catch (Exception)
            {
                lblMensaje.Text = "No fue posible guardar la persona. Verifique los datos.";
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
            lblMensaje.Text = "";
        }

        private void LimpiarFormulario()
        {
            hfIdPersona.Value = "";
            txtCedula.Text = "";
            txtNombre.Text = "";
            txtTelefono.Text = "";

            if (ddlTipo.Items.Count > 0)
                ddlTipo.SelectedIndex = 0;

            gvPersonas.SelectedIndex = -1;
        }

        protected void gvPersonas_SelectedIndexChanged(object sender, EventArgs e)
        {
            int idPersona = Convert.ToInt32(
                gvPersonas.SelectedDataKey.Value
            );

            Persona persona = logica.Listar().Find(
                p => p.IdPersona == idPersona
            );

            if (persona != null)
            {
                hfIdPersona.Value = persona.IdPersona.ToString();
                txtCedula.Text = persona.Cedula;
                txtNombre.Text = persona.Nombre;
                txtTelefono.Text = persona.Telefono;

                ddlTipo.SelectedValue = persona.IdTipo.ToString();

                lblMensaje.Text = "Modificando la persona seleccionada.";
            }
        }

        protected void gvPersonas_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            try
            {
                int idPersona = Convert.ToInt32(
                    gvPersonas.DataKeys[e.RowIndex].Value
                );

                logica.Eliminar(idPersona);

                lblMensaje.Text = "Persona eliminada correctamente.";

                LimpiarFormulario();
                CargarPersonas();
            }
            catch (Exception)
            {
                lblMensaje.Text = "No fue posible eliminar la persona. Puede tener una cuenta de usuario asociada.";
            }
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx");
        }
    }
}
