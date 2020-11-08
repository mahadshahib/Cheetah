import UIKit
class CurveView:UIView {

    var once = true

    override func layoutSubviews() {
        super.layoutSubviews()

        if once {

            let bb = UIBezierPath()

            bb.move(to: CGPoint(x: 0, y: 0))
            bb.addLine(to: CGPoint(x: 0, y: self.frame.height))
        
            
            // the offset here is 40 you can play with it to increase / decrease the curve height

            bb.addQuadCurve(to: CGPoint(x: self.frame.width, y: self.frame.height), controlPoint: CGPoint(x: self.frame.width / 2 , y: self.frame.height + 60 ))
       
            bb.addLine(to: CGPoint(x: self.frame.width, y: 0))
            bb.addLine(to: CGPoint(x: 0, y: 0))
            bb.close()
            let l = CAShapeLayer()
            l.path = bb.cgPath
            l.fillColor =  ColorCompatibility.systemIndigo.cgColor
            l.shadowColor = ColorCompatibility.systemBackground.cgColor
            l.shadowOpacity = 0.8
            l.shadowOffset = .zero
            l.shadowRadius = 5
            l.shadowPath =  bb.cgPath
            l.shouldRasterize = true
           l.rasterizationScale = UIScreen.main.scale

       
            self.layer.insertSublayer(l,at:0)
        
            once = false
            
            
        }

    }

}
