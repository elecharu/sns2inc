using System.Security.Cryptography;
using System.Text;

namespace ItsDbApi;

/// <summary>
/// Byte-for-byte port of COMPJT/ITSLIB/00_Class/ItsSecurity.cs's DecDES/EncDES
/// (single DES, key used as both Key and IV, CBC/PKCS7 defaults) so this server
/// can read the same encrypted config files the WPF clients already use
/// (ITS_CONFIG_MARIA.xml, mssql.config) without re-typing DB credentials anywhere new.
/// </summary>
public static class ItsDes
{
    private const string DefaultKey = "***";

    public static string Decrypt(string str) => Decrypt(str, DefaultKey);

    public static string Decrypt(string str, string key)
    {
        byte[] keyBytes = Encoding.UTF8.GetBytes(key);
        if (keyBytes.Length != 8)
            throw new ArgumentException("Key length must be 8 byte.");

        if (str.Trim().Length < 12) return "";

        byte[] encData = Convert.FromBase64String(str);
        using var des = DES.Create();
        des.Key = keyBytes;
        des.IV = keyBytes;
        using var decryptor = des.CreateDecryptor();
        using var ms = new MemoryStream();
        using (var cs = new CryptoStream(ms, decryptor, CryptoStreamMode.Write))
        {
            cs.Write(encData, 0, encData.Length);
            cs.FlushFinalBlock();
        }
        return Encoding.UTF8.GetString(ms.ToArray());
    }

    public static string Encrypt(string str) => Encrypt(str, DefaultKey);

    public static string Encrypt(string str, string key)
    {
        byte[] keyBytes = Encoding.UTF8.GetBytes(key);
        if (keyBytes.Length != 8)
            throw new ArgumentException("Key length must be 8 byte.");

        byte[] strBytes = Encoding.UTF8.GetBytes(str);
        using var des = DES.Create();
        des.Key = keyBytes;
        des.IV = keyBytes;
        using var encryptor = des.CreateEncryptor();
        using var ms = new MemoryStream();
        using (var cs = new CryptoStream(ms, encryptor, CryptoStreamMode.Write))
        {
            cs.Write(strBytes, 0, strBytes.Length);
            cs.FlushFinalBlock();
        }
        return Convert.ToBase64String(ms.ToArray());
    }
}
