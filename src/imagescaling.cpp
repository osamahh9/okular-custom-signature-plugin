/*
    SPDX-FileCopyrightText: 2023 g10 Code GmbH
    SPDX-FileContributor: Sune Stolborg Vuorela <sune@vuorela.dk>

    SPDX-License-Identifier: GPL-2.0-or-later
*/
#include "imagescaling.h"
#include <QPainter>
#include <QFontMetrics>

QImage imagescaling::scaleAndFitCanvas(const QImage &input, QSize expectedSize, const QString &signerName, const QString &dateTimeStr, bool drawTextBelow)
{
    if (input.isNull() || expectedSize.isEmpty()) {
        return input;
    }

    QImage canvas(expectedSize, QImage::Format_ARGB32_Premultiplied);
    canvas.fill(Qt::transparent);

    QPainter painter(&canvas);
    painter.setRenderHint(QPainter::Antialiasing, true);
    painter.setRenderHint(QPainter::SmoothPixmapTransform, true);
    painter.setRenderHint(QPainter::TextAntialiasing, true);

    if (drawTextBelow) {
        int textRegionHeight = qMax(24, expectedSize.height() * 35 / 100);
        int imgRegionHeight = qMax(10, expectedSize.height() - textRegionHeight);

        // Scale signature image into top 65% region
        QSize topRegion(expectedSize.width(), imgRegionHeight);
        QImage scaledImg = input.scaled(topRegion, Qt::KeepAspectRatio, Qt::SmoothTransformation);
        QPoint imgPos((expectedSize.width() - scaledImg.width()) / 2, (imgRegionHeight - scaledImg.height()) / 2);
        painter.drawImage(imgPos, scaledImg);

        // Prepare text lines
        QString name = signerName.isEmpty() ? QStringLiteral("OSAMA SULAIMAN DAWOOD MOHAMMED") : signerName;
        QString line1 = QStringLiteral("Signed by: ") + name;
        QString line2 = QStringLiteral("Date: ") + dateTimeStr;

        int fontSize = qMax(7, textRegionHeight / 3);
        QFont font(QStringLiteral("Sans Serif"), fontSize, QFont::Bold);
        painter.setFont(font);

        // Scale down font if text is wider than bounding box
        while (font.pointSize() > 6 &&
               (QFontMetrics(font).horizontalAdvance(line1) > (expectedSize.width() - 6) ||
                QFontMetrics(font).horizontalAdvance(line2) > (expectedSize.width() - 6))) {
            font.setPointSize(font.pointSize() - 1);
            painter.setFont(font);
        }

        painter.setPen(QColor(17, 17, 17));
        int textY = imgRegionHeight + QFontMetrics(font).ascent() + 1;
        painter.drawText(QPoint(3, textY), line1);
        painter.drawText(QPoint(3, textY + QFontMetrics(font).height() + 1), line2);
    } else {
        QImage scaledImg = input.scaled(expectedSize, Qt::KeepAspectRatio, Qt::SmoothTransformation);
        QPoint imgPos((expectedSize.width() - scaledImg.width()) / 2, (expectedSize.height() - scaledImg.height()) / 2);
        painter.drawImage(imgPos, scaledImg);
    }

    return canvas;
}
