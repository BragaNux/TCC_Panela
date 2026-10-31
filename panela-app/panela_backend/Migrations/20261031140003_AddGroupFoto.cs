using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddGroupFoto : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "FotoEm",
                table: "Groups",
                type: "timestamp with time zone",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FotoEm",
                table: "Groups");
        }
    }
}
