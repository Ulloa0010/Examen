
using Examen.CapaDatos;
using Examen.CapaLogica;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Examen.CapaPresentacion
{
    public partial class CatalogoUsuarios : System.Web.UI.Page
    {
        private UsuariosLogica logica = new UsuariosLogica();
        private PersonasLogica personasLogica = new PersonasLogica();
        private RolesLogica rolesLogica = new RolesLogica();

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
                CargarPersonas();
                CargarRoles();
                CargarUsuarios();
            }
        }

        private void CargarPersonas(int? idPersonaSeleccionada = null)
        {
            List<Usuario> usuarios = logica.Listar();

            var personas = personasLogica.Listar()
                .Where(p =>
                    !usuarios.Any(u => u.IdPersona == p.IdPersona) ||
                    p.IdPersona == idPersonaSeleccionada)
                .ToList();

            ddlPersona.DataSource = personas;
            ddlPersona.DataTextField = "Nombre";
            ddlPersona.DataValueField = "IdPersona";
            ddlPersona.DataBind();

            ddlPersona.Items.Insert(
                0,
                new ListItem("Seleccione una persona", "")
            );

            if (idPersonaSeleccionada.HasValue &&
                ddlPersona.Items.FindByValue(
                    idPersonaSeleccionada.Value.ToString()) != null)
            {
                ddlPersona.SelectedValue =
                    idPersonaSeleccionada.Value.ToString();
            }
        }

        private void CargarRoles()
        {
            ddlRol.DataSource = rolesLogica.Listar();
            ddlRol.DataTextField = "Descripcion";
            ddlRol.DataValueField = "IdRol";
            ddlRol.DataBind();

            ddlRol.Items.Insert(
                0,
                new ListItem("Seleccione un rol", "")
            );
        }

        private void CargarUsuarios()
        {
            gvUsuarios.DataSource = logica.Listar();
            gvUsuarios.DataBind();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                bool esNuevo =
                    string.IsNullOrWhiteSpace(hfIdUsuario.Value);

                if (esNuevo &&
                    string.IsNullOrWhiteSpace(ddlPersona.SelectedValue))
                {
                    lblMensaje.Text = "Seleccione una persona.";
                    return;
                }

                if (string.IsNullOrWhiteSpace(ddlRol.SelectedValue))
                {
                    lblMensaje.Text = "Seleccione un rol.";
                    return;
                }

                if (string.IsNullOrWhiteSpace(txtCorreo.Text))
                {
                    lblMensaje.Text = "El correo es obligatorio.";
                    return;
                }

                if (esNuevo &&
                    string.IsNullOrWhiteSpace(txtContrasena.Text))
                {
                    lblMensaje.Text = "La contraseña es obligatoria.";
                    return;
                }

                if (!string.IsNullOrWhiteSpace(txtContrasena.Text) &&
                    txtContrasena.Text != txtConfirmarContrasena.Text)
                {
                    lblMensaje.Text = "Las contraseñas no coinciden.";
                    return;
                }

                Usuario usuario = new Usuario
                {
                    IdRol = Convert.ToInt32(ddlRol.SelectedValue),
                    Correo = txtCorreo.Text.Trim(),
                    Activo = Convert.ToBoolean(ddlActivo.SelectedValue)
                };

                if (esNuevo)
                {
                    usuario.IdPersona =
                        Convert.ToInt32(ddlPersona.SelectedValue);

                    logica.Insertar(usuario, txtContrasena.Text);

                    lblMensaje.Text =
                        "Usuario registrado correctamente.";
                }
                else
                {
                    usuario.IdUsuario =
                        Convert.ToInt32(hfIdUsuario.Value);

                    string nuevaContrasena =
                        string.IsNullOrWhiteSpace(txtContrasena.Text)
                            ? null
                            : txtContrasena.Text;

                    logica.Modificar(usuario, nuevaContrasena);

                    lblMensaje.Text =
                        "Usuario modificado correctamente.";
                }

                LimpiarFormulario();
                CargarPersonas();
                CargarUsuarios();
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible guardar el usuario. Verifique los datos.";
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
            lblMensaje.Text = "";
        }

        private void LimpiarFormulario()
        {
            hfIdUsuario.Value = "";

            txtCorreo.Text = "";
            txtContrasena.Text = "";
            txtConfirmarContrasena.Text = "";

            ddlPersona.Enabled = true;

            if (ddlPersona.Items.Count > 0)
                ddlPersona.ClearSelection();

            if (ddlPersona.Items.FindByValue("") != null)
                ddlPersona.Items.FindByValue("").Selected = true;

            if (ddlRol.Items.Count > 0)
                ddlRol.SelectedIndex = 0;

            ddlActivo.SelectedValue = "true";

            gvUsuarios.SelectedIndex = -1;
            btnGuardar.Text = "Guardar";
        }

        protected void gvUsuarios_SelectedIndexChanged(
            object sender, EventArgs e)
        {
            int idUsuario = Convert.ToInt32(
                gvUsuarios.SelectedDataKey.Value);

            Usuario usuario = logica.Listar().Find(
                u => u.IdUsuario == idUsuario);

            if (usuario != null)
            {
                CargarPersonas(usuario.IdPersona);

                hfIdUsuario.Value = usuario.IdUsuario.ToString();

                txtCorreo.Text = usuario.Correo;

                ddlRol.SelectedValue = usuario.IdRol.ToString();
                ddlActivo.SelectedValue =
                    usuario.Activo.ToString().ToLower();

                ddlPersona.Enabled = false;

                txtContrasena.Text = "";
                txtConfirmarContrasena.Text = "";

                btnGuardar.Text = "Modificar";

                lblMensaje.Text =
                    "Modificando usuario. Deje la contraseña vacía si desea conservarla.";
            }
        }

        protected void gvUsuarios_RowDeleting(
            object sender, GridViewDeleteEventArgs e)
        {
            try
            {
                int idUsuario = Convert.ToInt32(
                    gvUsuarios.DataKeys[e.RowIndex].Value);

                logica.Eliminar(idUsuario);

                lblMensaje.Text =
                    "Usuario eliminado correctamente.";

                LimpiarFormulario();
                CargarPersonas();
                CargarUsuarios();
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible eliminar el usuario. Puede tener exámenes registrados.";
            }
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx");
        }
    }
}
