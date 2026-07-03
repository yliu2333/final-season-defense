//
//  GameViewController.swift
//  Final Season Defense
//
//  Created by Yuliang Liu on 11/18/25.
//

import UIKit
import SpriteKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let view = self.view as? SKView {
            // 用逻辑分辨率 180×320 创建场景
            let sceneSize = CGSize(width: 180, height: 320)
            let scene = GameScene(size: sceneSize)

            // 竖屏，逻辑上是 180 宽 320 高
            scene.scaleMode = .aspectFit   // 或 .aspectFill，看你以后效果，先用 .aspectFit 比较安全

            view.presentScene(scene)

            view.ignoresSiblingOrder = true
            view.showsFPS = true
            view.showsNodeCount = true
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
