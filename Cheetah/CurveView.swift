import UIKit
class CurveView:UIView {

    var once = true

    override func layoutSubviews() {
        super.layoutSubviews()

        if once {

            let bb = UIBezierPath()
            let origin = self.superview?.bounds
            let diffrentH = self.superview?.safeAreaInsets
            bb.move(to: CGPoint(x: origin!.minX, y: origin!.minY))
            bb.addLine(to: CGPoint(x: 0, y: self.frame.height + diffrentH!.top))
            bb.addQuadCurve(to: CGPoint(x: self.frame.width, y: self.frame.height + diffrentH!.top), controlPoint: CGPoint(x: self.frame.width / 2 , y: self.frame.height + diffrentH!.top + 60 ))
       
            bb.addLine(to: CGPoint(x: origin!.maxX, y: origin!.minY))
            bb.addLine(to: CGPoint(x: origin!.minX, y: origin!.minY))
            bb.close()
            let l = CAShapeLayer()
            l.path = bb.cgPath
            
            l.fillColor = UIColor.red.cgColor
  
            
            let gradient = CAGradientLayer()
            gradient.frame = bb.bounds
            gradient.colors = [ColorCompatibility.gradEnd.cgColor, ColorCompatibility.gradStart.cgColor]
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.mask = l
         
            self.superview!.layer.insertSublayer(gradient,at:0)
            self.layer.masksToBounds = false
            
               let shadowLayer = CALayer()
            shadowLayer.frame = l.bounds
            shadowLayer.shadowOpacity = 1
            shadowLayer.shadowColor = ColorCompatibility.systemBackground.cgColor
            shadowLayer.shadowOffset = CGSize(width: 0, height: 2)
            shadowLayer.shadowRadius = 10
            shadowLayer.shadowPath =  bb.cgPath
            shadowLayer.shouldRasterize = true
            shadowLayer.rasterizationScale = UIScreen.main.scale
            self.superview!.layer.insertSublayer(shadowLayer, at: 0)
            
       
            
          
            
        
            once = false
            
            
        }

    }

}
