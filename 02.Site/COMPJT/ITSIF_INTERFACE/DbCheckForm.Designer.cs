namespace ITSIF_INTERFACE
{
    partial class DbCheckForm
    {
        private System.ComponentModel.IContainer components = null;

        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        private void InitializeComponent()
        {
            this.pnlTop = new System.Windows.Forms.Panel();
            this.lblTitle = new System.Windows.Forms.Label();
            this.lblSummary = new System.Windows.Forms.Label();
            this.chkProblemOnly = new System.Windows.Forms.CheckBox();
            this.btnRecheck = new System.Windows.Forms.Button();
            this.btnClose = new System.Windows.Forms.Button();
            this.pnlBody = new System.Windows.Forms.Panel();
            this.dgvResult = new System.Windows.Forms.DataGridView();
            this.CHK_GROUP = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.CHK_ITEM = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.CHK_TARGET = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.CHK_RESULT = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.CHK_MSG = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.pnlTop.SuspendLayout();
            this.pnlBody.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvResult)).BeginInit();
            this.SuspendLayout();
            //
            // pnlTop
            //
            this.pnlTop.BackColor = System.Drawing.Color.White;
            this.pnlTop.Controls.Add(this.lblTitle);
            this.pnlTop.Controls.Add(this.lblSummary);
            this.pnlTop.Controls.Add(this.chkProblemOnly);
            this.pnlTop.Controls.Add(this.btnRecheck);
            this.pnlTop.Controls.Add(this.btnClose);
            this.pnlTop.Dock = System.Windows.Forms.DockStyle.Top;
            this.pnlTop.Location = new System.Drawing.Point(0, 0);
            this.pnlTop.Name = "pnlTop";
            this.pnlTop.Size = new System.Drawing.Size(1100, 84);
            this.pnlTop.TabIndex = 0;
            //
            // lblTitle
            //
            this.lblTitle.AutoSize = true;
            this.lblTitle.Font = new System.Drawing.Font("맑은 고딕", 14.25F, System.Drawing.FontStyle.Bold);
            this.lblTitle.ForeColor = System.Drawing.Color.FromArgb(((int)(((byte)(30)))), ((int)(((byte)(41)))), ((int)(((byte)(59)))));
            this.lblTitle.Location = new System.Drawing.Point(22, 14);
            this.lblTitle.Name = "lblTitle";
            this.lblTitle.Size = new System.Drawing.Size(84, 25);
            this.lblTitle.TabIndex = 0;
            this.lblTitle.Text = "DB 점검";
            //
            // lblSummary
            //
            this.lblSummary.AutoSize = true;
            this.lblSummary.Font = new System.Drawing.Font("맑은 고딕", 9.75F, System.Drawing.FontStyle.Bold);
            this.lblSummary.ForeColor = System.Drawing.Color.FromArgb(((int)(((byte)(100)))), ((int)(((byte)(116)))), ((int)(((byte)(139)))));
            this.lblSummary.Location = new System.Drawing.Point(24, 50);
            this.lblSummary.Name = "lblSummary";
            this.lblSummary.Size = new System.Drawing.Size(60, 17);
            this.lblSummary.TabIndex = 1;
            this.lblSummary.Text = "점검 중...";
            //
            // chkProblemOnly
            //
            this.chkProblemOnly.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.chkProblemOnly.AutoSize = true;
            this.chkProblemOnly.Location = new System.Drawing.Point(744, 28);
            this.chkProblemOnly.Name = "chkProblemOnly";
            this.chkProblemOnly.Size = new System.Drawing.Size(98, 19);
            this.chkProblemOnly.TabIndex = 2;
            this.chkProblemOnly.Text = "문제만 보기";
            this.chkProblemOnly.UseVisualStyleBackColor = true;
            this.chkProblemOnly.CheckedChanged += new System.EventHandler(this.chkProblemOnly_CheckedChanged);
            //
            // btnRecheck
            //
            this.btnRecheck.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnRecheck.BackColor = System.Drawing.Color.FromArgb(((int)(((byte)(37)))), ((int)(((byte)(99)))), ((int)(((byte)(235)))));
            this.btnRecheck.Cursor = System.Windows.Forms.Cursors.Hand;
            this.btnRecheck.FlatAppearance.BorderColor = System.Drawing.Color.FromArgb(((int)(((byte)(37)))), ((int)(((byte)(99)))), ((int)(((byte)(235)))));
            this.btnRecheck.FlatAppearance.BorderSize = 0;
            this.btnRecheck.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRecheck.Font = new System.Drawing.Font("맑은 고딕", 9.75F, System.Drawing.FontStyle.Bold);
            this.btnRecheck.ForeColor = System.Drawing.Color.White;
            this.btnRecheck.Location = new System.Drawing.Point(858, 20);
            this.btnRecheck.Name = "btnRecheck";
            this.btnRecheck.Size = new System.Drawing.Size(104, 34);
            this.btnRecheck.TabIndex = 3;
            this.btnRecheck.Text = "다시 점검";
            this.btnRecheck.UseVisualStyleBackColor = false;
            this.btnRecheck.Click += new System.EventHandler(this.btnRecheck_Click);
            //
            // btnClose
            //
            this.btnClose.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnClose.BackColor = System.Drawing.Color.FromArgb(((int)(((byte)(241)))), ((int)(((byte)(245)))), ((int)(((byte)(249)))));
            this.btnClose.Cursor = System.Windows.Forms.Cursors.Hand;
            this.btnClose.DialogResult = System.Windows.Forms.DialogResult.Cancel;
            this.btnClose.FlatAppearance.BorderColor = System.Drawing.Color.FromArgb(((int)(((byte)(203)))), ((int)(((byte)(213)))), ((int)(((byte)(225)))));
            this.btnClose.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnClose.Font = new System.Drawing.Font("맑은 고딕", 9.75F);
            this.btnClose.Location = new System.Drawing.Point(970, 20);
            this.btnClose.Name = "btnClose";
            this.btnClose.Size = new System.Drawing.Size(104, 34);
            this.btnClose.TabIndex = 5;
            this.btnClose.Text = "닫기";
            this.btnClose.UseVisualStyleBackColor = false;
            //
            // pnlBody
            //
            this.pnlBody.Controls.Add(this.dgvResult);
            this.pnlBody.Dock = System.Windows.Forms.DockStyle.Fill;
            this.pnlBody.Location = new System.Drawing.Point(0, 84);
            this.pnlBody.Name = "pnlBody";
            this.pnlBody.Padding = new System.Windows.Forms.Padding(16, 12, 16, 16);
            this.pnlBody.Size = new System.Drawing.Size(1100, 596);
            this.pnlBody.TabIndex = 1;
            //
            // dgvResult
            //
            this.dgvResult.Columns.AddRange(new System.Windows.Forms.DataGridViewColumn[] {
            this.CHK_GROUP,
            this.CHK_ITEM,
            this.CHK_TARGET,
            this.CHK_RESULT,
            this.CHK_MSG});
            this.dgvResult.Dock = System.Windows.Forms.DockStyle.Fill;
            this.dgvResult.Location = new System.Drawing.Point(16, 12);
            this.dgvResult.Name = "dgvResult";
            this.dgvResult.Size = new System.Drawing.Size(1068, 568);
            this.dgvResult.TabIndex = 0;
            //
            // CHK_GROUP
            //
            this.CHK_GROUP.FillWeight = 7F;
            this.CHK_GROUP.HeaderText = "구분";
            this.CHK_GROUP.Name = "CHK_GROUP";
            //
            // CHK_ITEM
            //
            this.CHK_ITEM.FillWeight = 14F;
            this.CHK_ITEM.HeaderText = "항목";
            this.CHK_ITEM.Name = "CHK_ITEM";
            //
            // CHK_TARGET
            //
            this.CHK_TARGET.FillWeight = 18F;
            this.CHK_TARGET.HeaderText = "대상";
            this.CHK_TARGET.Name = "CHK_TARGET";
            //
            // CHK_RESULT
            //
            this.CHK_RESULT.FillWeight = 7F;
            this.CHK_RESULT.HeaderText = "결과";
            this.CHK_RESULT.Name = "CHK_RESULT";
            //
            // CHK_MSG
            //
            this.CHK_MSG.FillWeight = 54F;
            this.CHK_MSG.HeaderText = "내용";
            this.CHK_MSG.Name = "CHK_MSG";
            //
            // DbCheckForm
            //
            this.AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.FromArgb(((int)(((byte)(241)))), ((int)(((byte)(245)))), ((int)(((byte)(249)))));
            this.CancelButton = this.btnClose;
            this.ClientSize = new System.Drawing.Size(1100, 680);
            this.Controls.Add(this.pnlBody);
            this.Controls.Add(this.pnlTop);
            this.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.MinimizeBox = false;
            this.MinimumSize = new System.Drawing.Size(800, 400);
            this.Name = "DbCheckForm";
            this.ShowInTaskbar = false;
            this.StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
            this.Text = "DB 점검";
            this.Shown += new System.EventHandler(this.DbCheckForm_Shown);
            this.pnlTop.ResumeLayout(false);
            this.pnlTop.PerformLayout();
            this.pnlBody.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.dgvResult)).EndInit();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.Panel pnlTop;
        private System.Windows.Forms.Label lblTitle;
        private System.Windows.Forms.Label lblSummary;
        private System.Windows.Forms.CheckBox chkProblemOnly;
        private System.Windows.Forms.Button btnRecheck;
        private System.Windows.Forms.Button btnClose;
        private System.Windows.Forms.Panel pnlBody;
        private System.Windows.Forms.DataGridView dgvResult;
        private System.Windows.Forms.DataGridViewTextBoxColumn CHK_GROUP;
        private System.Windows.Forms.DataGridViewTextBoxColumn CHK_ITEM;
        private System.Windows.Forms.DataGridViewTextBoxColumn CHK_TARGET;
        private System.Windows.Forms.DataGridViewTextBoxColumn CHK_RESULT;
        private System.Windows.Forms.DataGridViewTextBoxColumn CHK_MSG;
    }
}
