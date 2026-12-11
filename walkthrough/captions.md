# Tickora walkthrough: caption timeline

`tickora_walkthrough.mp4`: 3:10, 1920×1080, no audio. On-screen captions explain each step.
Slow stretches of the recording are sped up (at most 2×), but each caption stays on screen long enough to read.

| Time | Section | Caption |
|---|---|---|
| 0:04 | First launch | First launch: ₹1,00,000 in virtual funds. Every screen is marked as a simulated market. |
| 0:09 | Feature 1 · Watchlists | A default watchlist is created on first launch. Each row shows the live price and change. |
| 0:13 | Feature 1 · Watchlists | Create a watchlist. Names are checked: empty, too long or duplicate names (ignoring case) are refused. |
| 0:19 | Feature 1 · Watchlists | A new list starts empty, with a clear next step. |
| 0:22 | Feature 1 · Watchlists | Add stocks from the 10 listed stocks. Adding a stock does not buy it. |
| 0:27 | Feature 1 · Watchlists | Edit mode: drag the handle to reorder. |
| 0:30 | Feature 1 · Watchlists | Remove a stock, with Undo. |
| 0:33 | Feature 1 · Watchlists | Rename the list. Deleting asks for confirmation first. |
| 0:39 | Feature 2 · Live market feed | One simulated feed drives every screen. A row flashes green when its price rises and red when it falls. |
| 0:45 | Feature 2 · Live market feed | Feed diagnostics: configured and measured tick rate, one feed instance, live subscriber count. |
| 0:50 | Feature 2 · Live market feed | Stress: 50 ticks per second. The same feed is reconfigured, never recreated. |
| 0:54 | Feature 2 · Live market feed | 50 ticks per second across 10 stocks. Only the rows whose price changed rebuild. |
| 1:00 | Feature 2 · Live market feed | Extreme: 100 ticks per second. |
| 1:02 | Feature 2 · Live market feed | Pause stops the feed (as when the app goes to the background); Resume restarts it. |
| 1:08 | Feature 3 · Buy and sell | Tap a stock to open its order ticket, already filled in. |
| 1:10 | Feature 3 · Buy and sell | The price and the order estimate update on every tick. |
| 1:14 | Feature 3 · Buy and sell | Checked as you type: parts of a share are refused… |
| 1:18 | Feature 3 · Buy and sell | …and so is an order you cannot afford, with the exact shortfall. |
| 1:22 | Feature 3 · Buy and sell | Max fills in the most shares the virtual funds can buy. |
| 1:25 | Feature 3 · Buy and sell | Buy 10 shares. Funds, holding and order are saved in one database transaction, or not at all. |
| 1:30 | Feature 3 · Buy and sell | The result shows the execution price, amount paid and funds left. Back cannot submit it again. |
| 1:36 | Feature 3 · Buy and sell | Two more buys, so the portfolio has three holdings. |
| 1:43 | Feature 3 · Buy and sell | Selling a stock you do not own is refused. |
| 1:46 | Feature 3 · Buy and sell | Selling more shares than you own is refused too. |
| 1:50 | Feature 3 · Buy and sell | Sell 4 of the 10 TCS shares. |
| 1:53 | Feature 3 · Buy and sell | A sale adds the money back and shows the realised profit or loss. |
| 1:58 | Feature 4 · Holdings and live P&L | Each holding: quantity, average cost, live price, current value and P&L in rupees and percent. |
| 2:04 | Feature 4 · Holdings and live P&L | The summary is worked out in the same pass as the rows, so it always equals their total. |
| 2:09 | Feature 4 · Holdings and live P&L | Sorted by P&L, highest first. A row moves when its P&L crosses zero. |
| 2:14 | Feature 4 · Holdings and live P&L | Sort by current value or by symbol. |
| 2:17 | Feature 4 · Holdings and live P&L | Tap a holding to sell it. Selling every share removes the holding. |
| 2:22 | Feature 4 · Holdings and live P&L | Orders: every order, newest first, with Buy and Sell filters. |
| 2:26 | Feature 4 · Holdings and live P&L | Each order opens its full details. |
| 2:30 | Home | Home brings it together: account value, market pulse, a watchlist preview and recent orders. |
| 2:35 | Home | The ? button explains the terms used on each screen, in plain language. |
| 2:43 | After a restart | The app was closed and opened again. Funds and account value are read back from the local SQLite database. |
| 2:50 | After a restart | Watchlists keep their stocks, their order and their names. |
| 2:53 | After a restart | Holdings and the full order history are restored. |
| 2:57 | After a restart | Tickora starts in dark. Settings switches to light, or to follow the device. |
