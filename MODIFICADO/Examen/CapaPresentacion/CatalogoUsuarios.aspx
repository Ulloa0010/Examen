
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CatalogoUsuarios.aspx.cs" Inherits="Examen.CapaPresentacion.CatalogoUsuarios" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Administración de usuarios</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body class="pagina-roles">
    <form id="form1" runat="server">

        <main class="contenedor-roles">

            <section class="tarjeta-roles">

                <header class="encabezado-roles">
                    <h1>Administración de usuarios</h1>
                    <p>Registra y administra las cuentas de usuario del sistema.</p>
                </header>

                <div class="formulario-rol">

                    <asp:HiddenField ID="hfIdUsuario" runat="server" />

                    <div class="campo">
                        <label for="ddlPersona">Persona asociada</label>
                        <asp:DropDownList ID="ddlPersona" runat="server">
                        </asp:DropDownList>
                    </div>

                    <div class="campo">
                        <label for="ddlRol">Rol</label>
                        <asp:DropDownList ID="ddlRol" runat="server">
                        </asp:DropDownList>
                    </div>

                    <div class="campo">
                        <label for="txtCorreo">Correo electrónico</label>
                        <asp:TextBox ID="txtCorreo" runat="server"
                            MaxLength="150"
                            TextMode="Email"
                            placeholder="Ingrese el correo electrónico">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="txtContrasena">Contraseña</label>
                        <asp:TextBox ID="txtContrasena" runat="server"
                            MaxLength="100"
                            TextMode="Password"
                            placeholder="Ingrese la contraseña">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="txtConfirmarContrasena">Confirmar contraseña</label>
                        <asp:TextBox ID="txtConfirmarContrasena" runat="server"
                            MaxLength="100"
                            TextMode="Password"
                            placeholder="Confirme la contraseña">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="ddlActivo">Estado de la cuenta</label>
                        <asp:DropDownList ID="ddlActivo" runat="server">
                            <asp:ListItem Text="Activo" Value="true" />
                            <asp:ListItem Text="Inactivo" Value="false" />
                        </asp:DropDownList>
                    </div>

                    <asp:Label ID="lblMensaje" runat="server"
                        CssClass="mensaje-roles">
                    </asp:Label>

                    <div class="acciones-rol">

                        <asp:Button ID="btnGuardar" runat="server"
                            Text="Guardar"
                            CssClass="boton-roles boton-guardar"
                            OnClick="btnGuardar_Click" />

                        <asp:Button ID="btnLimpiar" runat="server"
                            Text="Limpiar"
                            CssClass="boton-roles boton-limpiar"
                            OnClick="btnLimpiar_Click"
                            CausesValidation="false" />

                    </div>
                </div>

                <section class="seccion-tabla">
                    <h2>Usuarios registrados</h2>

                    <div class="tabla-roles-contenedor">

                        <asp:GridView ID="gvUsuarios" runat="server"
                            AutoGenerateColumns="False"
                            DataKeyNames="IdUsuario"
                            CssClass="tabla-roles"
                            GridLines="None"
                            Width="100%"
                            HeaderStyle-CssClass="tabla-roles-encabezado"
                            RowStyle-CssClass="tabla-roles-fila"
                            AlternatingRowStyle-CssClass="tabla-roles-fila-alterna"
                            OnSelectedIndexChanged="gvUsuarios_SelectedIndexChanged"
                            OnRowDeleting="gvUsuarios_RowDeleting">

                            <Columns>
                                <asp:BoundField DataField="IdUsuario" HeaderText="ID" />
                                <asp:BoundField DataField="Nombre" HeaderText="Persona" />
                                <asp:BoundField DataField="Correo" HeaderText="Correo" />
                                <asp:BoundField DataField="Rol" HeaderText="Rol" />
                                <asp:CheckBoxField DataField="Activo" HeaderText="Activo" />

                                <asp:CommandField ShowSelectButton="True"
                                    SelectText="Editar" />

                                <asp:CommandField ShowDeleteButton="True"
                                    DeleteText="Eliminar" />
                            </Columns>

                        </asp:GridView>

                    </div>
                </section>

                <div class="acciones-volver">
                    <asp:Button ID="btnVolver" runat="server"
                        Text="Volver al inicio"
                        CssClass="boton-roles boton-volver"
                        OnClick="btnVolver_Click"
                        CausesValidation="false" />
                </div>

            </section>

        </main>

    </form>
</body>
</html>
