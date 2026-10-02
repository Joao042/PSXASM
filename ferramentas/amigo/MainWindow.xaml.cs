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

public class Poligono
{
    public Polygon poligono { get; }
    public Color Cor { get; }
    public Poligono(Color cor)
    {
        Cor = cor;
        poligono = new Polygon
        {
            Fill = new SolidColorBrush(cor),
            Points = new PointCollection()
        };

    }

    public void addPonto(Point ponto)
    {
        poligono.Points.Add(ponto);
    }

    public PointCollection getPoints()
    {
        return poligono.Points;
    }
    public Color getColor()
    {
        return Cor;
    }
}

public partial class MainWindow : Window
{
    private readonly List<Poligono> _poligonos = new();
    private Poligono? _poligono;
    private Polyline? _linhaPreview;
    



    public MainWindow()
    {
        InitializeComponent();
    }

    




    
    private void canva_mbe(object objeto, MouseButtonEventArgs m)
    {
       
        var ponto = m.GetPosition(canva);
        Color cor = colorwheel.SelectedColor;
        
        if(_poligono == null)
        {
            _poligono = new Poligono(cor);
            canva.Children.Add(_poligono.poligono);
        }
        _poligono.addPonto(ponto);
        if(_poligono.getPoints().Count == 3)
        {
            ApagarPrev();
            _poligonos.Add(_poligono);
            _poligono = null;
        }

    }

    private Boolean ExistePoligono(Poligono? polygon)
    {
        if (polygon == null || polygon.getPoints() == null|| polygon.getPoints().Count == 0) return false;
        return true;
    }

    private void AtualizarPrev(Point pontoMouse)
    {

        if (_linhaPreview == null)
        {
            _linhaPreview = new Polyline
            {
                Stroke = Brushes.White,
                StrokeThickness = 0.3,
                StrokeDashArray = new DoubleCollection { 2, 1 }
            };
            canva.Children.Add(_linhaPreview);
        }
        var preview = new PointCollection();
        foreach (var p in _poligono!.getPoints())
            preview.Add(p);
        preview.Add(pontoMouse);
        _linhaPreview.Points = preview;

    }

    private void canva_mm(object objeto, MouseEventArgs m)
    {
        if (!ExistePoligono(_poligono))
        {
            ApagarPrev();
            return;
        }

        var pontoMouse = m.GetPosition(canva);
        AtualizarPrev(pontoMouse);

    }

    private void ApagarPrev()
    {
        canva.Children.Remove(_linhaPreview);
        _linhaPreview = null;

    }
}

