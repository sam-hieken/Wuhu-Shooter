using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Pages with a shared title and page number.
    public class PagedInfo : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] GameObject[] pages;
        [SerializeField] string[] englishTitles, germanTitles, frenchTitles;
        [SerializeField] TMP_Text header;
        [SerializeField] Image pageNumber;
        [SerializeField] Sprite[] pageNumbers;
#pragma warning restore 0649

        public int Page { get; private set; }

        void OnEnable()
        {
            session.Settings.Changed += ShowTitle;
            Page = 0;
            Show();
        }

        void OnDisable() => session.Settings.Changed -= ShowTitle;

        public void Turn(bool forth)
        {
            Page = (Page + (forth ? 1 : pages.Length - 1)) % pages.Length;
            Show();
        }

        void Show()
        {
            ShowTitle();
            foreach (var page in pages) page.SetActive(false);
            pages[Page].SetActive(true);
            pageNumber.sprite = pageNumbers[Page];
        }

        void ShowTitle()
        {
            int language = session.Settings.Language;
            var titles = language == GameSettings.German ? germanTitles : language == GameSettings.French ? frenchTitles : englishTitles;
            header.SetText(titles[Page]);
        }
    }
}
