using System;

namespace ItsDbApi
{
    /// <summary>
    /// DB 오류를 화면에 보낼 문구로 바꾼다. 원문은 호출하는 쪽에서 서버 기록에만 남긴다.
    /// </summary>
    public static class DbErrorMessage
    {
        public const string Default = "DB 처리 중 오류가 발생했습니다.";

        public static string ToClient(Exception ex)
        {
            if (ex == null) return Default;
            int number = 0;
            MySql.Data.MySqlClient.MySqlException my = ex as MySql.Data.MySqlClient.MySqlException;
            if (my != null) number = my.Number;
            return ToClient(ex.Message, number);
        }

        public static string ToClient(string message, int errorNumber)
        {
            if (string.IsNullOrEmpty(message)) return Default;

            // 프로시저의 SIGNAL SQLSTATE '45000' (오류 번호 1644) 은 업무 메시지
            if (errorNumber == 1644) return message;

            if (message.Contains("테이블을 찾을 수 없습니다")) return "네트워크 접속 오류 발생";
            if (message.Contains("Lock wait timeout")) return "DB 데이터 처리 오류 발생";
            if (message.Contains("Subquery returns more than 1")) return "하위 테이블 중복데이터 발생";
            if (message.Contains("Incorrect number of arguments for PROCEDURE")) return "프로시저 파라미터 갱신 필요";
            if (message.Contains("where clause is ambiguous")) return "데이터 조회조건 확인 필요";
            if (message.Contains("Column count doesn't match value count")) return "INSERT 컬럼 숫자 확인 필요";
            if (message.Contains("Duplicate entry")) return "데이터 등록 중복처리 발생";
            if (message.Contains("Result consisted of more than one row")) return "변수지정시 중복데이터 발생";
            if (message.Contains("cannot be null"))
            {
                string q = Quoted(message);
                return (q != "" ? q : "") + "컬럼은 NULL값이 들어갈 수 없습니다.";
            }
            if (message.Contains("Truncated incorrect"))
            {
                string q = Quoted(message);
                return (q != "" ? q : "") + " 데이터형 변환 오류";
            }
            return Default;
        }

        // 메시지 안의 첫 ' 부터 마지막 ' 까지 (없으면 빈 문자열)
        private static string Quoted(string message)
        {
            int a = message.IndexOf('\'');
            int b = message.LastIndexOf('\'');
            if (a < 0 || b <= a) return "";
            return message.Substring(a, b - a + 1);
        }
    }
}
