using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MySql.Data.MySqlClient;
using System.Data;
using System.Text;
using System.Security;
using System.Security.Cryptography;

public partial class Login : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // 사용하지 않는 페이지
        // (로그인은 PDA_LOGIN.js → MariaCall.aspx 의 WEBSYSLOGIN 으로 한다)

    }
}