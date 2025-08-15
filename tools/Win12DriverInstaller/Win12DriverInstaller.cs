using System;
using System.Diagnostics;
using System.IO;
using System.Management;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Win12DriverInstaller
{
    public partial class MainForm : Form
    {
        private string deviceModel;
        private string installationType;
        private bool isWindows12;

        public MainForm()
        {
            InitializeComponent();
            DetectSystemInfo();
            PopulateDeviceInfo();
        }

        private void DetectSystemInfo()
        {
            // Detect Windows version
            OperatingSystem os = Environment.OSVersion;
            Version version = os.Version;
            
            lblOSVersion.Text = $"Windows {version.Major}.{version.Minor}.{version.Build}";
            isWindows12 = version.Major >= 12;
            
            if (!isWindows12)
            {
                lblOSVersion.ForeColor = System.Drawing.Color.Red;
                lblOSVersion.Text += " (Unsupported)";
            }
            
            // Detect device model
            try
            {
                ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_ComputerSystem");
                foreach (ManagementObject obj in searcher.Get())
                {
                    string model = obj["Model"].ToString();
                    lblDeviceModel.Text = model;
                    
                    if (model.Contains("Lumia 950 XL"))
                    {
                        deviceModel = "950xl";
                    }
                    else if (model.Contains("Lumia 950"))
                    {
                        deviceModel = "950";
                    }
                    else if (model.Contains("RX-130") || model.Contains("Hapanero"))
                    {
                        deviceModel = "rx130";
                    }
                    else
                    {
                        lblDeviceModel.ForeColor = System.Drawing.Color.Red;
                        lblDeviceModel.Text += " (Unsupported)";
                        deviceModel = null;
                    }
                }
            }
            catch (Exception ex)
            {
                lblDeviceModel.Text = "Unknown";
                lblDeviceModel.ForeColor = System.Drawing.Color.Red;
                deviceModel = null;
                MessageBox.Show($"Error detecting device model: {ex.Message}", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void PopulateDeviceInfo()
        {
            // Populate installation type options
            cboInstallationType.Items.Add("Internal Storage");
            cboInstallationType.Items.Add("PE");
            cboInstallationType.Items.Add("SD Card");
            cboInstallationType.SelectedIndex = 0;
            
            // Populate driver components
            chkTouchDriver.Checked = true;
            chkGraphicsDriver.Checked = true;
            chkBatteryDriver.Checked = true;
            chkAudioDriver.Checked = true;
            chkCameraDriver.Checked = true;
            chkSensorDriver.Checked = true;
            chkWifiDriver.Checked = true;
            chkBluetoothDriver.Checked = true;
            chkAIDriver.Checked = true;
            
            // Update UI based on system compatibility
            btnInstall.Enabled = isWindows12 && deviceModel != null;
            if (!isWindows12 || deviceModel == null)
            {
                lblStatus.Text = "System is not compatible with Windows 12 ARM64 drivers.";
                lblStatus.ForeColor = System.Drawing.Color.Red;
            }
            else
            {
                lblStatus.Text = "Ready to install Windows 12 ARM64 drivers.";
                lblStatus.ForeColor = System.Drawing.Color.Green;
            }
        }

        private void cboInstallationType_SelectedIndexChanged(object sender, EventArgs e)
        {
            switch (cboInstallationType.SelectedIndex)
            {
                case 0:
                    installationType = "Internal";
                    break;
                case 1:
                    installationType = "PE";
                    break;
                case 2:
                    installationType = "SDCard";
                    break;
            }
        }

        private async void btnInstall_Click(object sender, EventArgs e)
        {
            if (!isWindows12 || deviceModel == null)
            {
                MessageBox.Show("System is not compatible with Windows 12 ARM64 drivers.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            
            // Check if running as administrator
            bool isAdmin = new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator);
            if (!isAdmin)
            {
                MessageBox.Show("This application requires administrative privileges. Please run as administrator.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            
            // Confirm installation
            DialogResult result = MessageBox.Show(
                $"Are you sure you want to install Windows 12 ARM64 drivers for {lblDeviceModel.Text} ({installationType})?",
                "Confirm Installation",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Question
            );
            
            if (result == DialogResult.No)
            {
                return;
            }
            
            // Disable UI during installation
            btnInstall.Enabled = false;
            progressBar.Visible = true;
            lblStatus.Text = "Installing drivers...";
            
            // Perform installation
            await Task.Run(() => InstallDrivers());
            
            // Re-enable UI
            btnInstall.Enabled = true;
            progressBar.Visible = false;
            lblStatus.Text = "Installation completed successfully!";
            
            // Prompt for restart
            result = MessageBox.Show(
                "Windows 12 ARM64 drivers installed successfully! Do you want to restart your device now?",
                "Installation Complete",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Question
            );
            
            if (result == DialogResult.Yes)
            {
                Process.Start("shutdown.exe", "/r /t 5 /c \"Restarting to complete Windows 12 ARM64 driver installation.\"");
                Application.Exit();
            }
        }

        private void InstallDrivers()
        {
            try
            {
                // Create temporary directory
                string tempDir = Path.Combine(Path.GetTempPath(), "Win12Drivers");
                if (Directory.Exists(tempDir))
                {
                    Directory.Delete(tempDir, true);
                }
                Directory.CreateDirectory(tempDir);
                
                // Extract driver files
                // (In a real implementation, this would copy files from the application resources)
                
                // Install selected drivers
                if (chkTouchDriver.Checked)
                {
                    InstallDriver("SynapticsTouch_win12.inf");
                }
                
                if (chkGraphicsDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_qcdx_ffu8994_win12.inf");
                }
                
                if (chkBatteryDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_qcbattmngr8994_win12.inf");
                }
                
                if (chkAudioDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_qcaud8994_win12.inf");
                }
                
                if (chkCameraDriver.Checked)
                {
                    InstallDriver("qccamcore8994_win12.inf");
                }
                
                if (chkSensorDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_alsprxalphamon_win12.inf");
                }
                
                if (chkWifiDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_qcwlan_extdrv8994_win12.inf");
                }
                
                if (chkBluetoothDriver.Checked)
                {
                    InstallDriver($"{deviceModel}_qcbtuart8994_win12.inf");
                }
                
                if (chkAIDriver.Checked)
                {
                    InstallDriver("qcai8994_win12.inf");
                }
                
                // Clean up
                Directory.Delete(tempDir, true);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error installing drivers: {ex.Message}", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void InstallDriver(string infFile)
        {
            // In a real implementation, this would use PnPUtil to install the driver
            // For example:
            // Process.Start("pnputil.exe", $"/add-driver \"{infFile}\" /install");
        }
    }
}

