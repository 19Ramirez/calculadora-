import 'package:flutter/material.dart';

class Calculadora extends StatefulWidget {
  const Calculadora({Key? key}) : super(key: key);

  @override
  _CalculadoraState createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  String _display = '0';
  String _operacion = '';
  double _primerNumero = 0;
  double _segundoNumero = 0;
  bool _esperandoSegundoNumero = false;
  String _operadorPendiente = '';

  void _actualizarDisplay(String valor) {
    setState(() {
      if (_esperandoSegundoNumero) {
        _display = valor;
        _esperandoSegundoNumero = false;
      } else {
        _display = _display == '0' ? valor : _display + valor;
      }
    });
  }

  void _agregarPunto() {
    setState(() {
      if (_esperandoSegundoNumero) {
        _display = '0.';
        _esperandoSegundoNumero = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _limpiar() {
    setState(() {
      _display = '0';
      _primerNumero = 0;
      _segundoNumero = 0;
      _operacion = '';
      _esperandoSegundoNumero = false;
      _operadorPendiente = '';
    });
  }

  void _realizarOperacion(String operador) {
    double numero = double.parse(_display);

    if (_operadorPendiente.isNotEmpty && !_esperandoSegundoNumero) {
      _calcularResultado();
    }

    setState(() {
      _primerNumero = double.parse(_display);
      _operadorPendiente = operador;
      _esperandoSegundoNumero = true;
      _operacion = '$_primerNumero $operador';
    });
  }

  void _calcularResultado() {
    if (_operadorPendiente.isEmpty) return;

    _segundoNumero = double.parse(_display);
    double resultado = 0;

    try {
      switch (_operadorPendiente) {
        case '+':
          resultado = _primerNumero + _segundoNumero;
          break;
        case '-':
          resultado = _primerNumero - _segundoNumero;
          break;
        case '×':
          resultado = _primerNumero * _segundoNumero;
          break;
        case '÷':
          if (_segundoNumero == 0) {
            throw Exception('No se puede dividir entre cero');
          }
          resultado = _primerNumero / _segundoNumero;
          break;
        case '%':
          resultado = (_primerNumero * _segundoNumero) / 100;
          break;
      }

      setState(() {
        _display = _formatearResultado(resultado);
        _operacion = '$_primerNumero $_operadorPendiente $_segundoNumero =';
        _operadorPendiente = '';
        _esperandoSegundoNumero = false;
      });
    } catch (e) {
      setState(() {
        _display = 'Error';
        _operacion = 'Operación no válida';
      });
    }
  }

  String _formatearResultado(double resultado) {
    if (resultado % 1 == 0) {
      return resultado.toInt().toString();
    } else {
      // Limitar a 6 decimales
      return resultado.toStringAsFixed(6).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  void _cambiarSigno() {
    setState(() {
      double valor = double.parse(_display);
      _display = (-valor).toString();
    });
  }

  void _porcentaje() {
    setState(() {
      double valor = double.parse(_display);
      _display = (valor / 100).toString();
    });
  }

  void _eliminarUltimo() {
    setState(() {
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
    });
  }

  // Widget para botones numéricos
  Widget _botonNumero(String texto) {
    return Container(
      margin: const EdgeInsets.all(6),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey[800],
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _actualizarDisplay(texto),
          child: Container(
            height: 70,
            alignment: Alignment.center,
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget para botones de operación
  Widget _botonOperacion(String texto, {Color? color}) {
    return Container(
      margin: const EdgeInsets.all(6),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: color ?? Colors.orange,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _realizarOperacion(texto),
          child: Container(
            height: 70,
            alignment: Alignment.center,
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget para botones especiales
  Widget _botonEspecial(String texto, {Color? color, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.all(6),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: color ?? Colors.grey[600],
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            height: 70,
            alignment: Alignment.center,
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w400,
                color: color == null ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Calculadora',
          style: TextStyle(
            fontWeight: FontWeight.w300,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Área de display
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Operación anterior
                  Text(
                    _operacion,
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Display principal
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w200,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Teclado
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Primera fila
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _botonEspecial('C', color: Colors.grey, onTap: _limpiar)),
                        Expanded(child: _botonEspecial('⌫', color: Colors.grey, onTap: _eliminarUltimo)),
                        Expanded(child: _botonEspecial('%', color: Colors.grey, onTap: _porcentaje)),
                        Expanded(child: _botonOperacion('÷', color: Colors.orange)),
                      ],
                    ),
                  ),
                  
                  // Segunda fila
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _botonNumero('7')),
                        Expanded(child: _botonNumero('8')),
                        Expanded(child: _botonNumero('9')),
                        Expanded(child: _botonOperacion('×', color: Colors.orange)),
                      ],
                    ),
                  ),
                  
                  // Tercera fila
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _botonNumero('4')),
                        Expanded(child: _botonNumero('5')),
                        Expanded(child: _botonNumero('6')),
                        Expanded(child: _botonOperacion('-', color: Colors.orange)),
                      ],
                    ),
                  ),
                  
                  // Cuarta fila
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _botonNumero('1')),
                        Expanded(child: _botonNumero('2')),
                        Expanded(child: _botonNumero('3')),
                        Expanded(child: _botonOperacion('+', color: Colors.orange)),
                      ],
                    ),
                  ),
                  
                  // Quinta fila
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _botonEspecial('+/-', onTap: _cambiarSigno)),
                        Expanded(child: _botonNumero('0')),
                        Expanded(child: _botonEspecial('.', onTap: _agregarPunto)),
                        Expanded(child: _botonEspecial('=', color: Colors.green, onTap: _calcularResultado)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clase para cálculos matemáticos (lógica de negocio)
class CalculadoraMatematica {
  static double calcular(double num1, double num2, String operador) {
    switch (operador) {
      case '+':
        return num1 + num2;
      case '-':
        return num1 - num2;
      case '×':
        return num1 * num2;
      case '÷':
        if (num2 == 0) {
          throw ArgumentError('No se puede dividir entre cero');
        }
        return num1 / num2;
      case '%':
        return (num1 * num2) / 100;
      default:
        throw ArgumentError('Operador no válido: $operador');
    }
  }
}