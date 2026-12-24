// MouseSpeedToggle.win7.cs
// Zero-dependency Win32 global hotkey & tray utility for Windows 7 Legacy Edition.
// Strictly targets .NET Framework 3.5 / C# 3.0 syntax.
// Author: Fouchane (https://github.com/fouchanee)

using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

namespace XournalppAbyssWin7
{
    internal static class NativeMethods
    {
        public const uint SPI_GETMOUSESPEED = 0x0070;
        public const uint SPI_SETMOUSESPEED = 0x0071;
        public const uint SPIF_UPDATEINIFILE = 0x0001;
        public const uint SPIF_SENDCHANGE = 0x0002;

        public const int WM_HOTKEY = 0x0312;
        public const uint MOD_CONTROL = 0x0002;
        public const uint MOD_NOREPEAT = 0x4000;

        public const uint VK_1 = 0x31;
        public const uint VK_2 = 0x32;

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, ref int pvParam, uint fWinIni);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    }

    internal sealed class SpeedConfig
    {
        public int SlowSpeed;
        public int NormalSpeed;
        public int OriginalSpeed;

        public SpeedConfig()
        {
            SlowSpeed = 3;
            NormalSpeed = 10;
            OriginalSpeed = 10;
        }

        public static SpeedConfig LoadOrCreate(string iniPath)
        {
            SpeedConfig cfg = new SpeedConfig();
            int current = GetCurrentMouseSpeed();
            if (current >= 1 && current <= 20)
            {
                cfg.NormalSpeed = current;
                cfg.OriginalSpeed = current;
            }

            if (File.Exists(iniPath))
            {
                try
                {
                    string[] lines = File.ReadAllLines(iniPath);
                    for (int i = 0; i < lines.Length; i++)
                    {
                        string line = lines[i].Trim();
                        if (line.Length == 0 || line.StartsWith("#") || line.StartsWith(";"))
                        {
                            continue;
                        }
                        int eq = line.IndexOf('=');
                        if (eq <= 0) continue;

                        string key = line.Substring(0, eq).Trim().ToLower();
                        string valStr = line.Substring(eq + 1).Trim();
                        int val;
                        if (!int.TryParse(valStr, out val) || val < 1 || val > 20) continue;

                        if (key == "slow") cfg.SlowSpeed = val;
                        else if (key == "normal") cfg.NormalSpeed = val;
                        else if (key == "original") cfg.OriginalSpeed = val;
                    }
                }
                catch
                {
                    // Use defaults if INI is unreadable
                }
            }
            else
            {
                try
                {
                    string[] defaults = new string[] {
                        "# MouseSpeedToggle Win7 Configuration (1-20)",
                        "slow=" + cfg.SlowSpeed.ToString(),
                        "normal=" + cfg.NormalSpeed.ToString(),
                        "original=" + cfg.OriginalSpeed.ToString()
                    };
                    File.WriteAllLines(iniPath, defaults);
                }
                catch
                {
                    // Ignore write errors
                }
            }

            return cfg;
        }

        public static int GetCurrentMouseSpeed()
        {
            int speed = 10;
            if (NativeMethods.SystemParametersInfo(NativeMethods.SPI_GETMOUSESPEED, 0, ref speed, 0))
            {
                return speed;
            }
            return 10;
        }

        public static bool SetMouseSpeed(int speed)
        {
            if (speed < 1) speed = 1;
            if (speed > 20) speed = 20;
            return NativeMethods.SystemParametersInfo(
                NativeMethods.SPI_SETMOUSESPEED,
                0,
                (IntPtr)speed,
                NativeMethods.SPIF_UPDATEINIFILE | NativeMethods.SPIF_SENDCHANGE
            );
        }
    }

    internal sealed class HotkeyWindow : Form
    {
        private const int HOTKEY_SLOW_ID = 1;
        private const int HOTKEY_NORMAL_ID = 2;

        private readonly SpeedConfig _config;
        private readonly NotifyIcon _trayIcon;

        public HotkeyWindow(SpeedConfig config)
        {
            _config = config;

            ShowInTaskbar = false;
            WindowState = FormWindowState.Minimized;
            FormBorderStyle = FormBorderStyle.FixedToolWindow;
            Opacity = 0;

            ToolStripMenuItem slowItem = new ToolStripMenuItem(
                string.Format("Slow Writing Speed (Ctrl+1) [{0}]", _config.SlowSpeed),
                null,
                OnSlowClick
            );
            ToolStripMenuItem normalItem = new ToolStripMenuItem(
                string.Format("Normal Speed (Ctrl+2) [{0}]", _config.NormalSpeed),
                null,
                OnNormalClick
            );
            ToolStripMenuItem exitItem = new ToolStripMenuItem("Exit", null, OnExitClick);

            ContextMenuStrip menu = new ContextMenuStrip();
            menu.Items.Add(slowItem);
            menu.Items.Add(normalItem);
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add(exitItem);

            _trayIcon = new NotifyIcon();
            _trayIcon.Icon = SystemIcons.Application;
            _trayIcon.Text = "Xournal++ Abyss Mouse Speed (Ctrl+1 / Ctrl+2)";
            _trayIcon.ContextMenuStrip = menu;
            _trayIcon.Visible = true;
        }

        private void OnSlowClick(object sender, EventArgs e)
        {
            ApplySpeed(_config.SlowSpeed, "Slow");
        }

        private void OnNormalClick(object sender, EventArgs e)
        {
            ApplySpeed(_config.NormalSpeed, "Normal");
        }

        private void OnExitClick(object sender, EventArgs e)
        {
            Close();
        }

        protected override void SetVisibleCore(bool value)
        {
            if (!IsHandleCreated)
            {
                CreateHandle();
            }
            base.SetVisibleCore(false);
        }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);

            List<string> conflicts = new List<string>();
            if (!NativeMethods.RegisterHotKey(Handle, HOTKEY_SLOW_ID, NativeMethods.MOD_CONTROL | NativeMethods.MOD_NOREPEAT, NativeMethods.VK_1))
            {
                conflicts.Add("Ctrl+1");
            }
            if (!NativeMethods.RegisterHotKey(Handle, HOTKEY_NORMAL_ID, NativeMethods.MOD_CONTROL | NativeMethods.MOD_NOREPEAT, NativeMethods.VK_2))
            {
                conflicts.Add("Ctrl+2");
            }

            if (conflicts.Count > 0)
            {
                _trayIcon.ShowBalloonTip(
                    4000,
                    "Xournal++ Abyss Mouse Speed Conflict",
                    "Could not register: " + string.Join(", ", conflicts.ToArray()) + ". Use the system tray menu instead.",
                    ToolTipIcon.Warning
                );
            }
        }

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == NativeMethods.WM_HOTKEY)
            {
                int id = m.WParam.ToInt32();
                if (id == HOTKEY_SLOW_ID)
                {
                    ApplySpeed(_config.SlowSpeed, "Slow");
                }
                else if (id == HOTKEY_NORMAL_ID)
                {
                    ApplySpeed(_config.NormalSpeed, "Normal");
                }
            }
            base.WndProc(ref m);
        }

        private void ApplySpeed(int speed, string label)
        {
            SpeedConfig.SetMouseSpeed(speed);
            _trayIcon.Text = string.Format("Mouse Speed: {0} ({1})", label, speed);
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            NativeMethods.UnregisterHotKey(Handle, HOTKEY_SLOW_ID);
            NativeMethods.UnregisterHotKey(Handle, HOTKEY_NORMAL_ID);
            _trayIcon.Visible = false;
            _trayIcon.Dispose();
            base.OnFormClosing(e);
        }
    }

    internal static class Program
    {
        [STAThread]
        private static int Main(string[] args)
        {
            string exeDir = AppDomain.CurrentDomain.BaseDirectory;
            string iniPath = Path.Combine(exeDir, "mouse_speed.ini");
            SpeedConfig config = SpeedConfig.LoadOrCreate(iniPath);

            if (args.Length > 0)
            {
                string arg0 = args[0].Trim().ToLower();
                if (arg0 == "--restore")
                {
                    SpeedConfig.SetMouseSpeed(config.OriginalSpeed);
                    return 0;
                }
                if (arg0 == "--set" && args.Length > 1)
                {
                    int target;
                    if (int.TryParse(args[1], out target))
                    {
                        SpeedConfig.SetMouseSpeed(target);
                        return 0;
                    }
                    return 1;
                }
            }

            bool createdNew;
            using (Mutex mutex = new Mutex(true, "Local\\XournalppAbyssWin7MouseSpeed", out createdNew))
            {
                if (!createdNew)
                {
                    return 0;
                }

                Application.EnableVisualStyles();
                Application.SetCompatibleTextRenderingDefault(false);
                using (HotkeyWindow win = new HotkeyWindow(config))
                {
                    Application.Run(win);
                }
            }
            return 0;
        }
    }
}
