#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+-------------------------+-----/ /|#
#|--/ /---| Config mimetypes script |----/ /-|#
#|-/ /---+--------------------------+---/ /--|#

print_log -sec "PostFlight" -stat "Setting mimetypes"
if [ "${flg_DryRun}" -ne 1 ]; then
    # TODO: #PRIORITY-3 Vedere creare e copiare le applicazioni in ~/.local/share/applications
    # Ensure application directory exists for update-desktop-database
    # mkdir -p ~/.local/share/applications

    update-desktop-database ~/.local/share/applications

    # Open all images with imv
    if [[ -f /usr/share/applications/imv.desktop ]] || [[ -f ~/.local/share/applications/imv.desktop ]]; then
        xdg-mime default imv.desktop image/png
        xdg-mime default imv.desktop image/jpeg
        xdg-mime default imv.desktop image/gif
        xdg-mime default imv.desktop image/webp
        xdg-mime default imv.desktop image/bmp
        xdg-mime default imv.desktop image/tiff
    fi

    # Open PDFs with the Document Viewer
    if [[ -f /usr/share/applications/org.kde.okular.desktop ]] || [[ -f ~/.local/share/applications/org.kde.okular.desktop ]]; then
        xdg-mime default org.kde.okular.desktop application/pdf
    fi

    # Use Vivaldi as the default browser
    # TODO: #PRIORITY-4 #BROWSER mettere nel mimetype il browser corretto
    if [[ -f /usr/share/applications/vivaldi-stable.desktop ]] || [[ -f ~/.local/share/applications/vivaldi-stable.desktop ]]; then
        if [[ -z "$BROWSER" ]]; then
            xdg-settings set default-web-browser vivaldi-stable.desktop 2>/dev/null || true
            xdg-mime default vivaldi-stable.desktop x-scheme-handler/http
            xdg-mime default vivaldi-stable.desktop x-scheme-handler/https
        fi
    fi

    # Open video files with mpv
    if [[ -f /usr/share/applications/mpv.desktop ]] || [[ -f ~/.local/share/applications/mpv.desktop ]]; then
        xdg-mime default mpv.desktop video/mp4
        xdg-mime default mpv.desktop video/x-msvideo
        xdg-mime default mpv.desktop video/x-matroska
        xdg-mime default mpv.desktop video/x-flv
        xdg-mime default mpv.desktop video/x-ms-wmv
        xdg-mime default mpv.desktop video/mpeg
        xdg-mime default mpv.desktop video/ogg
        xdg-mime default mpv.desktop video/webm
        xdg-mime default mpv.desktop video/quicktime
        xdg-mime default mpv.desktop video/3gpp
        xdg-mime default mpv.desktop video/3gpp2
        xdg-mime default mpv.desktop video/x-ms-asf
        xdg-mime default mpv.desktop video/x-ogm+ogg
        xdg-mime default mpv.desktop video/x-theora+ogg
        xdg-mime default mpv.desktop application/ogg
    fi
fi

