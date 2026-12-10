using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class GetTag : BasePage
{
    public string TYPE = "";
    public string _FIND_TAG_HEAD = "";
    public string _FIND_GridField = "";
    public string _FIND_GridTitle = "";
    public string _FIND_GridWidth = "";
    public string _FIND_GridLength = "";
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            TYPE = Request["TYPE"].ToString();
        }
        catch { }

        if (TYPE == "FIND_HEAD")
        {
            // 검색 팝업은 DC_ 공용 프로시저만
            if (!System.Text.RegularExpressions.Regex.IsMatch(Request["PROC"] ?? "", @"^DC_[A-Z0-9_]+$"))
            {
                SqlGuard.LogEvent("FIND", "허용되지 않는 PROC", Request["PROC"]);
                Response.Write("ERROR: 허용되지 않는 요청입니다.");
                Response.End();
                return;
            }
            _FIND_TAG_HEAD = this.GetFindHead(Request["GPCD"].ToString(), Request["PROC"].ToString(), ref _FIND_GridField, ref _FIND_GridTitle, ref _FIND_GridWidth, ref _FIND_GridLength);
        }
    }
}