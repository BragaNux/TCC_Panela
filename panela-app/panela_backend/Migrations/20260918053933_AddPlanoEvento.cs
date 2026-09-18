using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddPlanoEvento : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // RF03 — planejamento prévio: PlanosEvento (1:1 com Groups),
            // ItensPlanejados (N:1 com Groups, responsável opcional em Users)
            // e o vínculo opcional Expenses.ItemPlanejadoId.
            //
            // Diferente da migration anterior, aqui não precisamos de
            // IF NOT EXISTS: nenhum desses objetos é criado pelo SQL ad-hoc
            // de bootstrap em Program.cs, então só esta migration os cria.
            // Revisada à mão: contém apenas as mudanças do RF03.
            migrationBuilder.AddColumn<Guid>(
                name: "ItemPlanejadoId",
                table: "Expenses",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "ItensPlanejados",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    GroupId = table.Column<Guid>(type: "uuid", nullable: false),
                    Descricao = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    Categoria = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: false),
                    ValorPrevisto = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    ResponsavelUserId = table.Column<Guid>(type: "uuid", nullable: true),
                    Ordem = table.Column<int>(type: "integer", nullable: false),
                    CriadoEm = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ItensPlanejados", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ItensPlanejados_Groups_GroupId",
                        column: x => x.GroupId,
                        principalTable: "Groups",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_ItensPlanejados_Users_ResponsavelUserId",
                        column: x => x.ResponsavelUserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.SetNull);
                });

            migrationBuilder.CreateTable(
                name: "PlanosEvento",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    GroupId = table.Column<Guid>(type: "uuid", nullable: false),
                    DataPrevista = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    Local = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    OrcamentoTotal = table.Column<decimal>(type: "numeric(18,2)", nullable: true),
                    CriadoEm = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    AtualizadoEm = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PlanosEvento", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PlanosEvento_Groups_GroupId",
                        column: x => x.GroupId,
                        principalTable: "Groups",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Expenses_ItemPlanejadoId",
                table: "Expenses",
                column: "ItemPlanejadoId");

            migrationBuilder.CreateIndex(
                name: "IX_ItensPlanejados_GroupId",
                table: "ItensPlanejados",
                column: "GroupId");

            migrationBuilder.CreateIndex(
                name: "IX_ItensPlanejados_ResponsavelUserId",
                table: "ItensPlanejados",
                column: "ResponsavelUserId");

            migrationBuilder.CreateIndex(
                name: "IX_PlanosEvento_GroupId",
                table: "PlanosEvento",
                column: "GroupId",
                unique: true);

            migrationBuilder.AddForeignKey(
                name: "FK_Expenses_ItensPlanejados_ItemPlanejadoId",
                table: "Expenses",
                column: "ItemPlanejadoId",
                principalTable: "ItensPlanejados",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Expenses_ItensPlanejados_ItemPlanejadoId",
                table: "Expenses");

            migrationBuilder.DropTable(
                name: "ItensPlanejados");

            migrationBuilder.DropTable(
                name: "PlanosEvento");

            migrationBuilder.DropIndex(
                name: "IX_Expenses_ItemPlanejadoId",
                table: "Expenses");

            migrationBuilder.DropColumn(
                name: "ItemPlanejadoId",
                table: "Expenses");
        }
    }
}
