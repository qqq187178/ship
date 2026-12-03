mainLandScene={
    clayer,
    sceneSp,
    touchArr={},
    multTouch=false,
    firstOldPos,
    secondOldPos,
    startPos=ccp(0,100),
    topPos=ccp(0,-100),
    minScale=0.9,
    maxScale=1.5,
    isMoving=false,
    isZooming=false,
    autoMoveAddPos,
    zoomMidPosForWorld,
    zoomMidPosForSceneSp,
    touchEnable=true,
    isMoved=false,
    isShowed=false,
    portSp,
    mainLandBuilds={},
    savePoint,
    portSpPoint=ccp(703,537),
    lastShowCloudTime=0,
    nextShowCloudTime=0, 
    hideBuildLvTip=false,
    lastShowBirdTime=0,
    nextShowBirdTime=0,
    lastTouchDownPoint=ccp(0,0),
}
--convertToWorldSpace
--convertToNodeSpace
--ccpMidpoint
function mainLandScene:show()
    
end
function mainLandScene:setVisible(vis)
    self.clayer:setVisible(vis)

end

function mainLandScene:initBuilds()

end

function mainLandScene:tick()

end

function mainLandScene:addBuild(bvo)
    
end

function mainLandScene:setShow()
   end

function mainLandScene:setHide()

end

function mainLandScene:showCloud()

end

function mainLandScene:showBirds(direct)
end


function mainLandScene:buildLvTipController(disPlay)

end

function mainLandScene:dispose()
    self.clayer=nil
    self.sceneSp=nil
    self.touchArr=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=ccp(0,130)
    self.topPos=ccp(0,-100)
    self.minScale=0.9
    self.maxScale=1.5
    self.isMoving=false
    self.isZooming=false
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=true
    self.isMoved=false
    self.isShowed=false
    self.portSp=nil
    self.mainLandBuilds={}
    self.savePoint=nil
    self.hideBuildLvTip=false
    --self.portSpPoint=ccp(688,544)
end