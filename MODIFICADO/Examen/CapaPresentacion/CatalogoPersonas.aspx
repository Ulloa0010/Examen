<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CatalogoPersonas.aspx.cs" Inherits="Examen.CapaPresentacion.CatalogoPersonas" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Administración de personas</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body class="pagina-roles">
    <form id="form1" runat="server">

        <main class="contenedor-roles">

            <section class="tarjeta-roles">

                <header class="encabezado-roles">
                    <h1>Administración de personas</h1>
                    <p>Registra y administra las personas del sistema.</p>
                </header>

                <div class="formulario-rol">

                    <asp:HiddenField ID="hfIdPersona" runat="server" />

                    <div class="campo">
                        <label for="txtCedula">Cédula</label>
                        <asp:TextBox ID="txtCedula" runat="server"
                            MaxLength="20"
                            placeholder="Ingrese la cédula">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="txtNombre">Nombre completo</label>
                        <asp:TextBox ID="txtNombre" runat="server"
                            MaxLength="100"
                            placeholder="Ingrese el nombre">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="txtTelefono">Teléfono (opcional)</label>
                        <asp:TextBox ID="txtTelefono" runat="server"
                            MaxLength="20"
                            placeholder="Ingrese el teléfono">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="ddlTipo">Tipo de persona</label>
                        <asp:DropDownList ID="ddlTipo" runat="server">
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
                    <h2>Personas registradas</h2>

                    <div class="tabla-roles-contenedor">

                        <asp:GridView ID="gvPersonas" runat="server"
                            AutoGenerateColumns="False"
                            DataKeyNames="IdPersona"
                            CssClass="tabla-roles"
                            GridLines="None"
                            Width="100%"
                            HeaderStyle-CssClass="tabla-roles-encabezado"
                            RowStyle-CssClass="tabla-roles-fila"
                            AlternatingRowStyle-CssClass="tabla-roles-fila-alterna"
                            OnSelectedIndexChanged="gvPersonas_SelectedIndexChanged"
                            OnRowDeleting="gvPersonas_RowDeleting">

                            <Columns>
                                <asp:BoundField DataField="IdPersona" HeaderText="ID" />
                                <asp:BoundField DataField="Cedula" HeaderText="Cédula" />
                                <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                                <asp:BoundField DataField="Telefono" HeaderText="Teléfono" />
                                <asp:BoundField DataField="TipoPersona" HeaderText="Tipo" />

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
