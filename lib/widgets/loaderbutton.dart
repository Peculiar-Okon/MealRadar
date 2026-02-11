import '../core.dart';

class LoaderTextButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;
  final String text;
  final double height;

  const LoaderTextButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
    required this.text,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading) ...[
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Text('Loading...', style: TextStyle(fontSize: 18)),
            ] else
              Text(text, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}


// class LoaderButton extends StatelessWidget {
//   final bool isLoading;
//   final VoidCallback? onPressed;
//   final String text;
//   final double height;

//   const LoaderButton({
//     super.key,
//     required this.isLoading,
//     required this.onPressed,
//     required this.text,
//     this.height = 50,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     return SizedBox(
//       width: double.infinity,
//       height: height,
//       child: ElevatedButton(
//         onPressed: isLoading ? null : onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: colorScheme.primary,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//         ),
//         child: AnimatedSwitcher(
//           duration: const Duration(milliseconds: 250),
//           transitionBuilder: (child, anim) => FadeTransition(
//             opacity: anim,
//             child: child,
//           ),
//           child: isLoading
//               ? SizedBox(
//                   height: 24,
//                   width: 24,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2.5,
//                     color: Colors.white,
//                   ),
//                 )
//               : Text(
//                   text,
//                   style: const TextStyle(fontSize: 18),
//                 ),
//         ),
//       ),
//     );
//   }
// }
