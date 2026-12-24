using System;
using System.Data;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

namespace XtraRpt
{
    public partial class R01B : DevExpress.XtraReports.UI.XtraReport
    {
        private const int EXIF_ORIENTATION = 0x0112;
        private const float PHOTO_MAX_PIXEL = 1000F;

        // 공무작업일지 첨부 사진 (R01 일지 뒤에 붙는 페이지), Visual Studio Report Designer 호환을 위한 기본 생성자
        public R01B()
        {
            InitializeComponent();
        }

        // 사진 목록(FILENAME, FILEURL)을 한 줄에 2장씩 바인딩
        public R01B(DataTable photos) : this()
        {
            DataTable rows = new DataTable();
            rows.Columns.Add("IMAGE_L", typeof(Image));
            rows.Columns.Add("TEXT_L", typeof(string));
            rows.Columns.Add("IMAGE_R", typeof(Image));
            rows.Columns.Add("TEXT_R", typeof(string));

            for (int i = 0; i < photos.Rows.Count; i++)
            {
                string side = i % 2 == 0 ? "_L" : "_R";
                if (side == "_L") rows.Rows.Add(rows.NewRow());

                DataRow row = rows.Rows[rows.Rows.Count - 1];
                Image photo = LOAD_PHOTO(photos.Rows[i]["FILEURL"].ToString());
                if (photo != null)
                {
                    row["IMAGE" + side] = photo;
                }
                else
                {
                    row["TEXT" + side] = "사진을 불러올 수 없습니다.\r\n" + photos.Rows[i]["FILENAME"];
                }
            }

            this.DataSource = rows;
        }

        // 사진을 찍은 방향대로 세우고 인쇄 크기로 줄임 (못 읽는 사진은 null)
        private static Image LOAD_PHOTO(string url)
        {
            try
            {
                using (Image source = R0602.LOAD_IMAGE(url))
                {
                    if (source == null) return null;

                    if (Array.IndexOf(source.PropertyIdList, EXIF_ORIENTATION) >= 0)
                    {
                        source.RotateFlip(EXIF_ROTATE(source.GetPropertyItem(EXIF_ORIENTATION).Value[0]));
                    }

                    float scale = Math.Min(1F, PHOTO_MAX_PIXEL / Math.Max(source.Width, source.Height));
                    int width = Math.Max(1, (int)(source.Width * scale));
                    int height = Math.Max(1, (int)(source.Height * scale));
                    Bitmap photo = new Bitmap(width, height, PixelFormat.Format24bppRgb);
                    using (Graphics g = Graphics.FromImage(photo))
                    {
                        g.Clear(Color.White);
                        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                        g.DrawImage(source, 0, 0, width, height);
                    }
                    return photo;
                }
            }
            catch
            {
                return null;
            }
        }

        // 휴대폰 사진 방향값(EXIF Orientation 1 - 8)을 회전·반전 값으로 변환
        private static RotateFlipType EXIF_ROTATE(int orientation)
        {
            switch (orientation)
            {
                case 2: return RotateFlipType.RotateNoneFlipX;
                case 3: return RotateFlipType.Rotate180FlipNone;
                case 4: return RotateFlipType.Rotate180FlipX;
                case 5: return RotateFlipType.Rotate90FlipX;
                case 6: return RotateFlipType.Rotate90FlipNone;
                case 7: return RotateFlipType.Rotate270FlipX;
                case 8: return RotateFlipType.Rotate270FlipNone;
                default: return RotateFlipType.RotateNoneFlipNone;
            }
        }

        public class MODEL_S1
        {
        }
    }
}
