from io import BytesIO
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.platypus import (
    SimpleDocTemplate, Table, TableStyle, Paragraph, Spacer
)
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle


def build_invoice_pdf(order, items) -> BytesIO:
    """
    order: Order model instance (id, total, status, created_at)
    items: list of OrderItem model instances (with .product relationship loaded)
    Returns a BytesIO buffer containing the PDF bytes.
    """
    buffer = BytesIO()
    doc = SimpleDocTemplate(
        buffer,
        pagesize=A4,
        topMargin=20 * mm,
        bottomMargin=20 * mm,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
    )

    styles = getSampleStyleSheet()
    title_style = ParagraphStyle(
        "TitleStyle", parent=styles["Title"], textColor=colors.HexColor("#2f3d2d"),
        fontSize=24, spaceAfter=2,
    )
    label_style = ParagraphStyle(
        "LabelStyle", parent=styles["Normal"], textColor=colors.HexColor("#4a5f42"),
        fontSize=10,
    )
    normal_style = styles["Normal"]

    elements = []

    # Header
    elements.append(Paragraph("understory", title_style))
    elements.append(Paragraph("Houseplants, shipped with care", label_style))
    elements.append(Spacer(1, 14 * mm))

    # Invoice meta
    meta_data = [
        ["Invoice for Order", f"#{order.id}"],
        ["Date", order.created_at.strftime("%B %d, %Y")],
        ["Status", order.status.capitalize()],
    ]
    meta_table = Table(meta_data, colWidths=[60 * mm, 100 * mm])
    meta_table.setStyle(TableStyle([
        ("FONTNAME", (0, 0), (0, -1), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 10),
        ("TEXTCOLOR", (0, 0), (-1, -1), colors.HexColor("#1c1a16")),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
    ]))
    elements.append(meta_table)
    elements.append(Spacer(1, 10 * mm))

    # Line items table
    table_data = [["Item", "Qty", "Unit Price", "Line Total"]]
    for item in items:
        line_total = item.quantity * item.price_at_purchase
        table_data.append([
            item.product.name,
            str(item.quantity),
            f"${item.price_at_purchase:.2f}",
            f"${line_total:.2f}",
        ])

    items_table = Table(table_data, colWidths=[80 * mm, 25 * mm, 35 * mm, 35 * mm])
    items_table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#2f3d2d")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 10),
        ("ALIGN", (1, 0), (-1, -1), "RIGHT"),
        ("ALIGN", (0, 0), (0, -1), "LEFT"),
        ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#ded6c1")),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f2efe6")]),
        ("TOPPADDING", (0, 0), (-1, -1), 6),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
    ]))
    elements.append(items_table)
    elements.append(Spacer(1, 6 * mm))

    # Total
    total_data = [["Total", f"${order.total:.2f}"]]
    total_table = Table(total_data, colWidths=[140 * mm, 35 * mm])
    total_table.setStyle(TableStyle([
        ("FONTNAME", (0, 0), (-1, -1), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 13),
        ("TEXTCOLOR", (0, 0), (-1, -1), colors.HexColor("#b5602f")),
        ("ALIGN", (1, 0), (1, -1), "RIGHT"),
        ("TOPPADDING", (0, 0), (-1, -1), 10),
    ]))
    elements.append(total_table)
    elements.append(Spacer(1, 20 * mm))

    elements.append(Paragraph("Thank you for shopping with Understory.", normal_style))

    doc.build(elements)
    buffer.seek(0)
    return buffer
