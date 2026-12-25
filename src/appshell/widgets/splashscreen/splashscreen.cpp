/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-Studio-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2022 Vivace Music Consultancy
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

#include "splashscreen.h"

#include <QApplication>
#ifdef Q_OS_WIN
#include <QAudioOutput>
#include <QMediaPlayer>
#endif
#include <QMouseEvent>
#include <QPainter>
#include <QScreen>
#include <QShowEvent>
#include <QTimer>
#include <QUrl>

#include <utility>

#include "loadingscreenview.h"
#include "newinstanceloadingscreenview.h"

using namespace mu::appshell;

#ifdef Q_OS_MAC
// Necessary to remove undesired background, so that we really get our rounded corners
static constexpr Qt::WindowFlags splashScreenWindowFlags = (Qt::SplashScreen | Qt::FramelessWindowHint) & ~Qt::Sheet | Qt::Window;
#else
static constexpr Qt::WindowFlags splashScreenWindowFlags = Qt::SplashScreen | Qt::FramelessWindowHint;
#endif

SplashScreen::SplashScreen(SplashScreen::SplashScreenType type, bool forNewScore,
                           const QString& openingFileName, bool playOpeningAudio)
    : QWidget(nullptr, splashScreenWindowFlags), m_playOpeningAudio(playOpeningAudio)
{
    setAttribute(Qt::WA_TranslucentBackground);

    switch (type) {
    case SplashScreen::Default:
        m_view = new LoadingScreenView(this);
        break;
    case SplashScreen::ForNewInstance:
        m_view = new NewInstanceLoadingScreenView(forNewScore, openingFileName, this);
        break;
    }

    setSize(m_view->size());

#ifdef Q_OS_WIN
    if (m_playOpeningAudio) {
        m_audioOutput = new QAudioOutput(this);
        m_audioPlayer = new QMediaPlayer(this);
        m_audioPlayer->setAudioOutput(m_audioOutput);

        m_audioLimitTimer = new QTimer(this);
        m_audioLimitTimer->setSingleShot(true);
        connect(m_audioLimitTimer, &QTimer::timeout, this, &SplashScreen::finishOpeningAudio);

        connect(m_audioPlayer, &QMediaPlayer::mediaStatusChanged, this, [this](QMediaPlayer::MediaStatus status) {
            if (status == QMediaPlayer::EndOfMedia) {
                finishOpeningAudio();
            }
        });
        connect(m_audioPlayer, &QMediaPlayer::errorOccurred, this,
                [this](QMediaPlayer::Error, const QString&) {
            finishOpeningAudio();
        });
        connect(m_audioPlayer, &QMediaPlayer::playbackStateChanged, this,
                [this](QMediaPlayer::PlaybackState state) {
            if (state == QMediaPlayer::PlayingState && !m_audioLimitTimer->isActive()) {
                m_audioLimitTimer->start(7000);
            }
        });
    }
#endif

    repaint();
}

bool SplashScreen::usesOpeningAudio() const
{
    return m_playOpeningAudio;
}

void SplashScreen::setOpeningAudioFinishedCallback(std::function<void()> callback)
{
    m_audioFinishedCallback = std::move(callback);
    if (m_openingAudioFinished && m_audioFinishedCallback) {
        QTimer::singleShot(0, this, [this]() {
            if (m_audioFinishedCallback) {
                auto callback = std::move(m_audioFinishedCallback);
                m_audioFinishedCallback = {};
                callback();
            }
        });
    }
}

void SplashScreen::showEvent(QShowEvent* event)
{
    QWidget::showEvent(event);
    startOpeningAudio();
}

void SplashScreen::mousePressEvent(QMouseEvent* event)
{
    if (m_playOpeningAudio && !m_openingAudioFinished) {
        finishOpeningAudio();
        event->accept();
        return;
    }

    QWidget::mousePressEvent(event);
}

void SplashScreen::startOpeningAudio()
{
#ifdef Q_OS_WIN
    if (!m_playOpeningAudio || !m_audioPlayer || m_openingAudioFinished) {
        return;
    }

    m_audioPlayer->setSource(QUrl(QStringLiteral("qrc:/resources/NGUZO_THABITI_intro.mp3")));
    m_audioPlayer->play();
#else
    finishOpeningAudio();
#endif
}

void SplashScreen::finishOpeningAudio()
{
    if (m_openingAudioFinished) {
        return;
    }

    m_openingAudioFinished = true;

    if (m_audioLimitTimer) {
        m_audioLimitTimer->stop();
    }
#ifdef Q_OS_WIN
    if (m_audioPlayer) {
        m_audioPlayer->stop();
    }
#endif

    if (m_audioFinishedCallback) {
        auto callback = std::move(m_audioFinishedCallback);
        m_audioFinishedCallback = {};
        callback();
    }

    update();
}

bool SplashScreen::event(QEvent* event)
{
    if (event->type() == QEvent::Paint) {
        QPainter painter(this);
        painter.setLayoutDirection(layoutDirection());
        draw(&painter);
    }

    return QWidget::event(event);
}

void SplashScreen::draw(QPainter* painter)
{
    if (m_view) {
        m_view->render(painter);
    }

    if (m_playOpeningAudio && !m_openingAudioFinished) {
        painter->save();
        painter->setPen(QColor("#F4F0E6"));
        QFont font = painter->font();
        font.setPointSize(8);
        painter->setFont(font);
        painter->drawText(rect().adjusted(0, 0, -18, -12), Qt::AlignBottom | Qt::AlignRight,
                          tr("Click anywhere to skip"));
        painter->restore();
    }
}

void SplashScreen::setSize(const QSize& size)
{
    if (m_view) {
        resize(m_view->size());

        if (screen()) {
            move(screen()->geometry().center() - QPoint(size.width() / 2, size.height() / 2));
        }
    }
}
