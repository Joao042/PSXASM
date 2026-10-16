using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

namespace amigo;

/// <summary>
/// Interaction logic for MainWindow.xaml
/// </summary>
public partial class MainWindow : Window
{
    public MainWindow()
    {
        InitializeComponent();
    }


    private Polygon? _poligono;
    private PointCollection? _pontos;
    private Line? _linhaPreview;
    

    public class C_poligono
    {
        public PointCollection Pontos { get; }
        public Color Cor { get; set; }
        public Polygon PolyPos { get; }

        public C_poligono(Color cor)//constructor
        {
            Cor = cor;
            Pontos = new PointCollection();
            PolyPos = new Polygon
            {
                Stroke = Brushes.White,
                StrokeThickness = 0.1;
                Fill = new SolidColorBrush(Color.)
                Points = Pontos
            }
        }
    }

   
    
    private void canva_mbe(object objeto, MouseButtonEventArgs m)
    {
       
        var ponto = m.GetPosition(canva);
        
        if(_poligono == null)
        {
            _pontos = new PointCollection();
            _poligono = new Polygon
            {
                Stroke = Brushes.White,
                StrokeThickness = 0,5,
                Fill = new SolidColorBrush(colorwheel.SelectedColor),
                Points = _pontos
            };
            canva.Children.Add(_poligono); 
        }
        _pontos!.Add(ponto);
        if(_linhaPreview != null)
        {
            _linhaPreview.X1 = ponto.X;
            _linhaPreview.Y1 = ponto.Y;
        }
       
        if (_pontos.Count == 3)
        {
            ApagarPrev();
            _poligono = null;
            _pontos = null;
        }

    }

    private Boolean ExistePoligono(Polygon? polygon, PointCollection? points)
    {
        if (polygon == null || points == null|| points.Count == 0) return false;
        return true;
    }



    private void canva_mm(object objeto, MouseEventArgs m)
    {
        if (!(ExistePoligono(_poligono, _pontos)))
        {
            ApagarPrev();
            return;
        }

        var pontoMouse = m.GetPosition(canva);
        var pontoPoly = _pontos[^1]; //nunca é nula, é verificado pelo ExistePoligono
        if(_linhaPreview == null)
        {
            _linhaPreview = new Line
            {
                Stroke = Brushes.White,
                StrokeThickness = 0.5,
                StrokeDashArray = new DoubleCollection { 2, 1 }
            };
            canva.Children.Add(_linhaPreview);
        }
        _linhaPreview.X2 = pontoMouse.X;
        _linhaPreview.Y2 = pontoMouse.Y;
        _linhaPreview.X1 = pontoPoly.X;
        _linhaPreview.Y1 = pontoPoly.Y;


    }

    private void ApagarPrev()
    {
        canva.Children.Remove(_linhaPreview);
        _linhaPreview = null;

    }
}



private void points2asm(PointCollection points, StringBuilder sb)
    {
        foreach (var point in points)
        {
            sb.AppendLine($"    .word {point.X}, {point.Y}");
        }

    })

