-- 海底蓝洞 选择buff
blueCaveDiceActionSD=newSmallDialog:new()

function blueCaveDiceActionSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/dockRefit/blueCaveDiceEffectImage")
	return nc
end

function blueCaveDiceActionSD:disposeOther()
    G_rp("public/dockRefit/blueCaveDiceEffectImage")
end

function blueCaveDiceActionSD:initOtherParams(params)
    if params and params.winFlag then
        self.winFlag = params.winFlag
    end
    if params and params.diceNum then
        self.diceNum = params.diceNum
    end
    if params and params.diceNeed then
        self.diceNeed = params.diceNeed
    end
end

function blueCaveDiceActionSD:init(params)
    -- 初始化参数
    self:initParams(params)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(0,0))
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    --遮罩层
    self.blackTouchCloseBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.blackTouchCloseBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.blackTouchCloseBg:setOpacity(180)
    self.blackTouchCloseBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.blackTouchCloseBg,1)

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 5), getlocal("blueCave_dicePrompt",{self.diceNeed}), G_getLS(22,18), 500,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom", childNum=5, isBold=true, fColor=G_ColorYellowPro})

    local delayStartTime = 0.01
    local diceFrameTime = 0.03

    local diceSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight/2), "blueCave_dice"..self.winFlag.."_"..self.diceNum..".png", {anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,opacity=0})
    local diceEffSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight/2), "blueCave_diceEff"..self.winFlag.."_1.png", {anchorCcp=ccp(0.5,0.5),childNum=1,noTouch=true,opacity=0})

    local function endHandler()
        self:closeNew()
    end

    local delay1 = CCDelayTime:create(delayStartTime+diceFrameTime*6)
    local fade1 = CCFadeTo:create(diceFrameTime, 255)
    local func1 = CCCallFunc:create(endHandler)
    diceSp:runAction(G_getActionSequence({delay1,fade1,CCDelayTime:create(2),func1}))

    G_addOneEff(self.bgLayer, ccp(self.dialogWidth * 0.5, self.dialogHeight * 0.5), 12, "blueCave_diceEff0_",{startIdx=1, delay=diceFrameTime, isOne = true, isblend=false, blendInfo={GL_SRC_ALPHA,GL_ONE}, isRemove=true, childNum=2, delayTime1=delayStartTime})
    
    local delay2 = CCDelayTime:create(delayStartTime+diceFrameTime*10)
    local fade2 = CCFadeTo:create(0.01, 255)
    local effAction = G_getImageSequenceAnimate("blueCave_diceEff"..self.winFlag.."_",1,self.winFlag==1 and 8 or 10,0.1,false)
    diceEffSp:runAction(G_getActionSequence({delay2,fade2,effAction}))
end
