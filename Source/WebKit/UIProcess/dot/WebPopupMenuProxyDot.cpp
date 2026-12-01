// SPDX-FileCopyrightText: 2026 Reion Wong <reionwong@gmail.com>
// SPDX-License-Identifier: BSD-3-Clause

#include "config.h"
#include "WebPopupMenuProxyDot.h"

#include "DotWebView.h"
#include "WebPopupItem.h"

namespace WebKit {

WebPopupMenuProxyDot::WebPopupMenuProxyDot(DotWebView& view, WebPopupMenuProxy::Client& client)
    : WebPopupMenuProxy(client)
    , m_view(view)
{
}

void WebPopupMenuProxyDot::showPopupMenu(const WebCore::IntRect& rect, WebCore::TextDirection, double, const Vector<WebPopupItem>& items, const PlatformPopupMenuData&, int32_t selectedIndex)
{
    if (m_view.showPopupMenu(*this, rect, items, selectedIndex))
        return;
    if (CheckedPtr client = this->client())
        client->failedToShowPopupMenu();
}

void WebPopupMenuProxyDot::hidePopupMenu()
{
    m_view.hidePopupMenu(*this);
}

void WebPopupMenuProxyDot::cancelTracking()
{
    hidePopupMenu();
}

void WebPopupMenuProxyDot::itemSelected(int32_t index)
{
    if (CheckedPtr client = this->client())
        client->valueChangedForPopupMenu(this, index);
}

} // namespace WebKit
