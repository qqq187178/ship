acXhlbDialog=commonDialog:new()

function acXhlbDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acXhlbDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xhlb then
            acXhlbVoApi:updata(sData.data.xhlb)
            self:initUI()
        end
    end
    socketHelper:xhlb_refresh(realSwitchSubTab)
end

function acXhlbDialog:initUI()
    local vo=acXhlbVoApi:getAcVo()
    local acVo=acXhlbVoApi:getAcVo()
    local cfg=vo.acCfg    
    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local imgStr=acXhlbVoApi:getVImg()[cfg.appear][1]
    local backSprite=CCSprite:create(imgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 80)
    self.bgLayer:addChild(backSprite,10)
    
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(acXhlbVoApi:getVImg()[cfg.appear][2], 80), getlocal("ac_xhlb_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110+acXhlbVoApi:getVImg()[cfg.appear][3],28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={self.tabStr,"\n",getlocal("ac_xhlb_tab1_info4"),"\n",getlocal("ac_xhlb_tab1_info3"),"\n",getlocal("ac_xhlb_tab1_info2"),"\n",getlocal("ac_xhlb_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
    backSprite:addChild(menuDesc,1) 

    --------------------------------------------------------

    self.tvH=G_VisibleSizeHeight-260
    self:initTop(self.bgLayer)
    self:initMid(self.bgLayer)
    -- local function callBack(...)
    --   return self:eventHandler(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,G_VisibleSizeHeight-320-35),nil)
    -- self.tv:setPosition(10, 35)
    -- self.bgLayer:addChild(self.tv)

    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv:setMaxDisToBottomOrTop(120)

    self:updateUI()
end

-- function acXhlbDialog:eventHandler(handler,fn,idx,cel)
--   if fn=="numberOfCellsInTableView" then
--     return 1
--   elseif fn=="tableCellSizeForIndex" then
--     local tmpSize = CCSizeMake(600,self.tvH)
--     return  tmpSize
--   elseif fn=="tableCellAtIndex" then
--     local cell=CCTableViewCell:new()
--     cell:autorelease()

--     self:initTop(cell)
--     self:initMid(cell)
    
--     return cell
--   elseif fn=="ccTouchBegan" then
--     self.isMoved=false
--     return true
--   elseif fn=="ccTouchMoved" then
--     self.isMoved=true
--   elseif fn=="ccTouchEnded"  then
--   end
-- end

function acXhlbDialog:initTop(backSprie)
    local vo=acXhlbVoApi:getAcVo()
    local cfg=vo.acCfg
    local titleW=600
    local proSy=self.tvH

    local titleLb = GetTTFLabel("", 20)
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setPosition(300,proSy)
    backSprie:addChild(titleLb)
    self.titleLb=titleLb

    proSy=proSy-50
    AddProgramTimer(backSprie, ccp(300, proSy), 101, 102, "", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(backSprie:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(backSprie:getChildByTag(103), "CCProgressTimer")
    timerSprite:setScaleX(500 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(35 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(500 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(35 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (500 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (35 / timerSprite:getContentSize().height))

    local perNum=(vo.gems%cfg.rechargeNum)/cfg.rechargeNum
    timerLabel:setString(getlocal("ac_redbagback_lb3",{vo.gems%cfg.rechargeNum,cfg.rechargeNum}))
    timerSprite:setPercentage(perNum*100)
    self.timerSprite=timerSprite
    self.timerLabel=timerLabel

    proSy=proSy-35
    -- local lineSp = CCSprite:createWithSpriteFrameName("new_result_line.png")
    -- lineSp:setScaleX(600/lineSp:getContentSize().width)
    -- lineSp:setScaleY(3/lineSp:getContentSize().height)
    -- lineSp:setPosition(titleW*0.5,proSy)
    -- backSprie:addChild(lineSp)

    proSy=proSy
    local descLb=GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(titleW*0.5,proSy)
    descLb:setColor(ccc3(211,211,211))
    backSprie:addChild(descLb)
    self.descLb=descLb
end

function acXhlbDialog:initMid(cell)
    local vo=acXhlbVoApi:getAcVo()
    local cfg=vo.acCfg
    local sy=self.tvH-135

    local function callFun()
        self:updateUI()
    end
    self.lList={}
    self.List={}
    for i=1,cfg.giftNum do
        local atDialog=acXhlbPageDialog:new(self)
        local layer=atDialog:init(self.layerNum,i,sy,callFun)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.lList[i]=layer
        self.List[i]=atDialog
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    self.pageNum=1
    local function onPage(topage)
        self.pageNum=topage
    end
    local posY = sy-200
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(G_VisibleSizeWidth-40,posY)
    
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos)--iconStr = "double11_pic_"..k

    local arrowImgStr=acXhlbVoApi:getVImg()[cfg.appear][4]
    local maskSpHeight=G_VisibleSizeHeight-130
    for k=1,3 do
        local leftMaskSp=CCSprite:createWithSpriteFrameName(arrowImgStr)
        leftMaskSp:setAnchorPoint(ccp(0,0))
        leftMaskSp:setPosition(0,38)
        leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
        self.bgLayer:addChild(leftMaskSp,6)

        local rightMaskSp=CCSprite:createWithSpriteFrameName(arrowImgStr)
        rightMaskSp:setFlipX(true)
        rightMaskSp:setAnchorPoint(ccp(0,0))
        rightMaskSp:setPosition(G_VisibleSizeWidth-rightMaskSp:getContentSize().width,38)
        rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
        self.bgLayer:addChild(rightMaskSp,6)
    end
end

function acXhlbDialog:updateUI()
    local vo = acXhlbVoApi:getAcVo()
    local cfg=vo.acCfg
    if vo and self.descLb then
        local maxNum=math.min(cfg.sellLimit, math.floor(vo.gems/cfg.rechargeNum)+cfg.freeNum)
        local lastNum=vo.buy
        local xxStr=cfg.costType==1 and "ac_xhlb_lb0" or "ac_xhlb_lb1"
        self.titleLb:setString(getlocal(xxStr,{vo.gems}))
        self.descLb:setString(getlocal("ac_xhlb_lb2",{lastNum,maxNum}))
        self.timerLabel:setString(getlocal("ac_redbagback_lb3",{vo.gems%cfg.rechargeNum,cfg.rechargeNum}))
        local perNum=(vo.gems%cfg.rechargeNum)/cfg.rechargeNum*100
        self.timerSprite:setPercentage(perNum)
    end
end

function acXhlbDialog:dispose()
    
end
