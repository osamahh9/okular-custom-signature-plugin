/*
    SPDX-FileCopyrightText: 2023 g10 Code GmbH
    SPDX-FileContributor: Sune Stolborg Vuorela <sune@vuorela.dk>

    SPDX-License-Identifier: GPL-2.0-or-later
*/
#include "imagescaling.h"
#include <QPainter>
#include <QFontMetrics>
#include <QDateTime>
#include <KSharedConfig>
#include <KConfigGroup>

enum class SignatureMode {
    ImageOnly,
    ImageAndText,
    Standard
};

class SignatureAppearanceBuilder
{
public:
    SignatureAppearanceBuilder(SignatureMode mode, const QString &signerName, const QString &dateTimeStr)
        : m_mode(mode)
        , m_signerName(signerName)
        , m_dateTimeStr(dateTimeStr)
    {
    }

    QImage build(const QImage &input, QSize expectedSize) const
    {
        if (input.isNull() || expectedSize.isEmpty()) {
            return input;
        }

        if (m_mode == SignatureMode::Standard) {
            auto scaled = input.scaled(expectedSize, Qt::KeepAspectRatio, Qt::SmoothTransformation);
            if (scaled.size() == expectedSize) {
                return scaled;
            }
            QImage canvas(expectedSize, QImage::Format_ARGB32);
            canvas.fill(Qt::transparent);
            auto scaledSize = scaled.size();
            QPoint topLeft((expectedSize.width() - scaledSize.width()) / 2, (expectedSize.height() - scaledSize.height()) / 2);
            QPainter painter(&canvas);
            painter.drawImage(topLeft, scaled);
            return canvas;
        }

        QImage canvas(expectedSize, QImage::Format_ARGB32_Premultiplied);
        canvas.fill(QColor(0, 0, 0, 0)); // Valid transparent color

        QPainter painter(&canvas);
        painter.setRenderHint(QPainter::Antialiasing, true);
        painter.setRenderHint(QPainter::SmoothPixmapTransform, true);
        painter.setRenderHint(QPainter::TextAntialiasing, true);

        if (m_mode == SignatureMode::ImageAndText) {
            int fontSize = qMax(8, expectedSize.height() / 10);
            QFont font(QStringLiteral("Sans Serif"), fontSize, QFont::Bold);
            painter.setFont(font);

            QFontMetrics fm(font);
            int lineSpacing = fm.lineSpacing();
            int textRegionHeight = (lineSpacing * 2) + 6;

            if (textRegionHeight > expectedSize.height() / 2) {
                fontSize = qMax(6, expectedSize.height() / 15);
                font.setPointSize(fontSize);
                painter.setFont(font);
                QFontMetrics fmNew(font);
                lineSpacing = fmNew.lineSpacing();
                textRegionHeight = (lineSpacing * 2) + 4;
            }

            int imgRegionHeight = qMax(5, expectedSize.height() - textRegionHeight);

            // Draw image in top region
            QSize topRegion(expectedSize.width(), imgRegionHeight);
            QImage scaledImg = input.scaled(topRegion, Qt::KeepAspectRatio, Qt::SmoothTransformation);
            QPoint imgPos((expectedSize.width() - scaledImg.width()) / 2, (imgRegionHeight - scaledImg.height()) / 2);
            painter.drawImage(imgPos, scaledImg);

            // Draw text in bottom region
            painter.setPen(QColor(17, 17, 17));
            QString name = m_signerName.isEmpty() ? QStringLiteral("OSAMA SULAIMAN DAWOOD MOHAMMED") : m_signerName;
            QString line1 = QStringLiteral("Signed by: ") + name;
            QString line2 = QStringLiteral("Date: ") + m_dateTimeStr;

            QFontMetrics fmFinal(font);
            while (font.pointSize() > 5 &&
                   (fmFinal.horizontalAdvance(line1) > (expectedSize.width() - 6) ||
                    fmFinal.horizontalAdvance(line2) > (expectedSize.width() - 6))) {
                font.setPointSize(font.pointSize() - 1);
                painter.setFont(font);
                fmFinal = QFontMetrics(font);
            }

            int textY = imgRegionHeight + fmFinal.ascent() + 2;
            painter.drawText(QPoint(3, textY), line1);
            painter.drawText(QPoint(3, textY + fmFinal.lineSpacing() + 1), line2);
        } else {
            // ImageOnly
            QImage scaledImg = input.scaled(expectedSize, Qt::KeepAspectRatio, Qt::SmoothTransformation);
            QPoint imgPos((expectedSize.width() - scaledImg.width()) / 2, (expectedSize.height() - scaledImg.height()) / 2);
            painter.drawImage(imgPos, scaledImg);
        }

        return canvas;
    }

private:
    SignatureMode m_mode;
    QString m_signerName;
    QString m_dateTimeStr;
};

QImage imagescaling::scaleAndFitCanvas(const QImage &input, QSize expectedSize)
{
    KSharedConfig::Ptr config = KSharedConfig::openConfig();
    KConfigGroup group = config->group(QStringLiteral("CustomSignature"));

    QString modeStr = group.readEntry(QStringLiteral("Mode"), QStringLiteral("image_only")).toLower();
    SignatureMode mode = SignatureMode::ImageOnly;
    if (modeStr == QStringLiteral("image_and_text")) {
        mode = SignatureMode::ImageAndText;
    } else if (modeStr == QStringLiteral("standard")) {
        mode = SignatureMode::Standard;
    }

    QString signerName = group.readEntry(QStringLiteral("SignerName"), QString());
    QString dateTimeStr = QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd hh:mm:ss t"));

    SignatureAppearanceBuilder builder(mode, signerName, dateTimeStr);
    return builder.build(input, expectedSize);
}
