
-- 火焰岛 活动介绍及奖励展示
fireLandInfoAndRewardSD=smallDialog:new()
function fireLandInfoAndRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 720

    return nc
end

function fireLandInfoAndRewardSD:init(layerNum,parent)

    self.layerNum=layerNum
    self.parent = parent
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
        spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("fireLand_title"),G_t4)
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local labelViewPosX = 20

    local subTitleLb = GetTTFLabelWrap(getlocal("fireLand_rewardDesc1"),G_getLS(22,20),CCSizeMake(self.dialogWidth-labelViewPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
    subTitleLb:setAnchorPoint(ccp(0,1))
    subTitleLb:setPosition(labelViewPosX,self.dialogHeight-60)
    dialogBg:addChild(subTitleLb)

    local labelViewPosY = subTitleLb:getPositionY()-subTitleLb:getContentSize().height-100
    local descStr = getlocal("fireLand_rewardDesc2",{fireLandVoApi:getConfig("bloodNums")})
    G_addLabelView(dialogBg, self.layerNum, 
        ccp(labelViewPosX,labelViewPosY), 
        CCSizeMake(self.dialogWidth-labelViewPosX*2,100), 
        descStr, {fontsize=G_getLS(20,16),fColor=G_tabTitleColorSelected})

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,labelViewPosY-10-15))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(self.dialogWidth/2,labelViewPosY-10)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local headerBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(bgWidth/2,bgHeight-5)
    self.blackBg:addChild(headerBg)

    local headerLb = GetTTFLabelWrap(getlocal("fireLand_rewardDesc"),G_getLS(22,20),CCSizeMake(headerBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
    headerLb:setPosition(getCenterPoint(headerBg))
    headerBg:addChild(headerLb)

    local poolNameTb = { "killRewardPool", "wreckRewardPool", "dmgRewardPool", }
    for k=1,3 do
        local subHeaderLb = GetTTFLabelWrap(getlocal("fireLand_rewardName"..k),G_getLS(20,18),CCSizeMake(bgWidth-labelViewPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        subHeaderLb:setAnchorPoint(ccp(0,1))
        subHeaderLb:setPosition(labelViewPosX,headerBg:getPositionY()-headerBg:getContentSize().height-20-(k-1)*146)
        subHeaderLb:setColor(G_PropertyColor19)
        self.blackBg:addChild(subHeaderLb)

        local rewardTb = FormatItem(fireLandVoApi:getConfig(poolNameTb[k])[1]["reward"])
        G_addRewardListTableView(self.blackBg,CCSizeMake(bgWidth-labelViewPosX*2,110),ccp(labelViewPosX-10,subHeaderLb:getPositionY()-subHeaderLb:getContentSize().height-110),self.layerNum,rewardTb,{isShowNum=false,cellWidth=115})
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

end

function fireLandInfoAndRewardSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




