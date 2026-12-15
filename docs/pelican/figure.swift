// A four-cell figure of real program outputs. Use the original 1280 by 720
// pixel grids without scaling, cropping, or overlaying any of their pixels.
import Foundation
import CoreText
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let folder = URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
let page = folder.appendingPathComponent("One call removed.jpg")
let w = 2688, h = 1816
let cs = CGColorSpace(name:CGColorSpace.sRGB)!
let g = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func ink(_ rgb:UInt32) -> CGColor {
    return CGColor(colorSpace:cs,components:[CGFloat(rgb>>16)/255,CGFloat(rgb>>8 & 255)/255,CGFloat(rgb & 255)/255,1])!
}
let paper = ink(0xfaf9f5), dark = ink(0x142828), quiet = ink(0x546766), accent = ink(0xb63417)
let canvas=CGRect(x:0,y:0,width:w,height:h)
g.setFillColor(paper)
g.fill(canvas)
g.setShouldAntialias(true)
@discardableResult func label(_ content:String, _ face:String, _ size:CGFloat, _ color:CGColor, _ x:CGFloat, _ y:CGFloat) -> CGFloat {
    let f=CTFontCreateWithName(face as CFString,size,nil)
    let attrs:[NSAttributedString.Key:Any]=[
        NSAttributedString.Key(kCTFontAttributeName as String):f,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String):color]
    let l=CTLineCreateWithAttributedString(NSAttributedString(string:content,attributes:attrs))
    g.textPosition=CGPoint(x:x,y:CGFloat(h)-y)
    CTLineDraw(l,g)
    return CGFloat(CTLineGetTypographicBounds(l,nil,nil,nil))
}
let left:CGFloat=48,right:CGFloat=1360
label("Original frame","Georgia",63,dark,left,81)
label("One call removed","Georgia",63,dark,right,81)
g.setFillColor(ink(0xd2d8d0))
g.fill(CGRect(x:48,y:h-113,width:2592,height:2))
func row(_ id:String, _ language:String, _ file:String, _ call:String, _ y:Int){
    let baseline=CGFloat(y-25)
    let len=label(language,"HelveticaNeue-Bold",43,dark,left,baseline)
    label(file,"HelveticaNeue",35,quiet,left+len+30,baseline)
    label("− "+call,"Menlo",35,accent,right,baseline)
    for (i,variant) in ["original","without"].enumerated() {
        let ref = folder.appendingPathComponent(id+"-"+variant+".png")
        let src = CGImageSourceCreateWithURL(ref as CFURL,nil)!
        let frame = CGImageSourceCreateImageAtIndex(src,0,nil)!
        precondition(frame.width==1280 && frame.height==720)
        g.draw(frame,in:CGRect(x:i==0 ? left:right,y:CGFloat(h-y-720),width:1280,height:720))
    }
}
row("r","R","rider.R  ·  line 41","pelican(t,phase,view)",199)
row("arm64","ARM64 assembly","rider.S  ·  line 68","bl pelican",1009)
label("Frame 72 of each film. The C++ renderer stays the same within each row.","HelveticaNeue",36,quiet,left,1787)
let out=CGImageDestinationCreateWithURL(page as CFURL,UTType.jpeg.identifier as CFString,1,nil)!
CGImageDestinationAddImage(out,g.makeImage()!,[kCGImageDestinationLossyCompressionQuality:0.94] as CFDictionary)
precondition(CGImageDestinationFinalize(out))
