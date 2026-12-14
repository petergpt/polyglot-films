use std::io::{self,Write};
#[path = "../scene.rs"] mod scene;
fn main(){
 let args:Vec<String>=std::env::args().collect();
 let w:usize=args[1].parse().unwrap();
 let h=w*9/16;
 let final_pass=args[2]=="1";
 let mut pixels=vec![0u8;w*h*3];
 let mut out=io::stdout().lock();
 eprintln!("ENGINE Rust 1.88 standard library");
 for f in args.iter().skip(3) {
    let n:u32=f.parse().unwrap();
    let start=std::time::Instant::now();
    pixels.fill(0);
    scene::render(w,h,n as f64/24.,final_pass,&mut pixels);
    out.write_all(&pixels).unwrap();
    out.flush().unwrap();
    eprintln!("EXPOSE {} {:.4}",n,start.elapsed().as_secs_f64());
 }
}
