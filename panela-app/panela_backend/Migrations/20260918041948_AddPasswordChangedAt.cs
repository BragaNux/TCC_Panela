using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddPasswordChangedAt : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Nota: "GroupId" em Notifications e a tabela "PasswordResets" já
            // existem em qualquer banco real (criados via SQL idempotente em
            // Program.cs, nunca formalizados numa migration EF antes desta).
            // Só adicionamos aqui o que é de fato novo, usando IF NOT EXISTS
            // pra esta migration também rodar limpa num banco totalmente
            // novo (onde o bootstrap do Program.cs já os cria antes/depois).
            migrationBuilder.Sql(
                "ALTER TABLE \"Users\" ADD COLUMN IF NOT EXISTS \"PasswordChangedAt\" timestamp with time zone NULL;");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "PasswordChangedAt",
                table: "Users");
        }
    }
}
