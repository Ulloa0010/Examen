
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CatalogoTipos.aspx.cs" Inherits="Examen.CapaPresentacion.CatalogoTipos" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Administración de tipos</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body class="pagina-roles">
    <form id="form1" runat="server">

        <main class="contenedor-roles">

            <section class="tarjeta-roles">

                <header class="encabezado-roles">
                    <h1>Administración de tipos</h1>
                    <p>Registra y administra los tipos del sistema.</p>
                </header>

                <div class="formulario-rol">

                    <asp:HiddenField ID="hfIdTipo" runat="server" />

                    <div class="campo">
                        <label for="txtDescripcion">Descripción del tipo</label>

                        <asp:TextBox ID="txtDescripcion" runat="server"
                            MaxLength="50"
                            placeholder="Ingrese la descripción del tipo">
                        </asp:TextBox>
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
                    <h2>Tipos registrados</h2>

                    <div class="tabla-roles-contenedor">

                        <asp:GridView ID="gvTipos" runat="server"
                            AutoGenerateColumns="False"
                            DataKeyNames="IdTipo"
                            CssClass="tabla-roles"
                            GridLines="None"
                            Width="100%"
                            HeaderStyle-CssClass="tabla-roles-encabezado"
                            RowStyle-CssClass="tabla-roles-fila"
                            AlternatingRowStyle-CssClass="tabla-roles-fila-alterna"
                            OnSelectedIndexChanged="gvTipos_SelectedIndexChanged"
                            OnRowDeleting="gvTipos_RowDeleting">

                            <Columns>
                                <asp:BoundField DataField="IdTipo" HeaderText="ID" />
                                <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />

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
