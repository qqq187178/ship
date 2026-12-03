acQgjzTab1_v4=commonDialog:new()

function acQgjzTab1_v4:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQgjzTab1_v4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQgjzTab1_v4:initTableView()
    local vo=acQgjzVoApi:getAcVo()

    local titleW=596
    local titleH=353
    local bgStr = "ac_qgjzBkg_v"..vo.appear..".jpg"
    if vo.appear == 5 then
        bgStr = "ac_qgjzBkg_v4.jpg"
    end
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr,CCRect(320,380,1,1),function () end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight-155 - 25))
    bottomBg:ignoreAnchorPointForPosition(false)
    bottomBg:setAnchorPoint(CCPointMake(0.5,1))
    bottomBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-155)
    self.bgLayer:addChild(bottomBg, 1)

    local backSprie = LuaCCSprite:createWithSpriteFrameName(bgStr,function () end)
    local timeX = titleW*0.5 + 142
    local timeY = titleH + 10
    backSprie:setOpacity(0)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-155))
    self.bgLayer:addChild(backSprie, 2)

    local iBtnStr1, iBtnStr2 = "yellow_info_btn.png","yellow_info_btnDown.png" -- i 的按钮图标
    local iBtnX, iBtnY = titleW - 15, titleH + 20

    -- 时间和描述下面的背景板
    local descBg = CCSprite:createWithSpriteFrameName("ac_qgjz_topDescBg_v4.png")
    descBg:setAnchorPoint(ccp(1, 1))
    descBg:setPosition(backSprie:getContentSize().width - 20, backSprie:getContentSize().height - 10)
    backSprie:addChild(descBg, 1)
    local devideLine = CCSprite:createWithSpriteFrameName("ac_qgjz_topLine_v4.png")
    devideLine:setAnchorPoint(ccp(1, 1))
    devideLine:setPosition(descBg:getContentSize().width - 9, descBg:getContentSize().height - 60)
    descBg:addChild(devideLine, 1)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,22)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(timeX, timeY)
    timeLb:setColor(ccc3(250, 235, 242))
    backSprie:addChild(timeLb,3)

    local desStr = getlocal("ac_qgjz_tab1_desc_v"..vo.appear)
    local desW,desX = 260,315
    local descY,descH = titleH - 150, 120

    local desLabel,lbss = G_LabelTableView(CCSizeMake(desW,descH),desStr,22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(desX, descY))  
    backSprie:addChild(desLabel,5)
    lbss:setColor(ccc3(202, 119, 165))

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_qgjz_tab1_info4"),"\n",getlocal("ac_qgjz_tab1_info3"),"\n",getlocal("ac_qgjz_tab1_info2"),"\n",getlocal("ac_qgjz_tab1_info1")}
        if vo and vo.appear and vo.appear>1 then
            tabStr={"\n",getlocal("ac_qgjz_tab1_info4"),"\n",getlocal("ac_qgjz_tab1_info3"),"\n",getlocal("ac_qgjz_tab1_info2"),"\n",getlocal("ac_qgjz_tab1_info1_v"..vo.appear)}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem(iBtnStr1, iBtnStr2, iBtnStr2,touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(iBtnX, iBtnY))
    backSprie:addChild(menuDesc,5) 

    --------------------------------------------------------

    self.tvH=G_VisibleSizeHeight-370-G_is5x(0,16)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,G_VisibleSizeHeight-365-35),nil)
    self.tv:setPosition(20, 25)
    self.bgLayer:addChild(self.tv, 3)

    self:updateUI()
end

function acQgjzTab1_v4:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(600,self.tvH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:initTop(cell)
        self:initMid(cell)
        -- self:initBottom(cell)
    
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acQgjzTab1_v4:initTop(backSprie)
    local vo=acQgjzVoApi:getAcVo()
    local titleW=600
    local proSy=self.tvH - 30

    -- 已充值
    local titleLb = G_addWrapLb(backSprie, ccp(3,proSy), getlocal("ac_tzdh_recharge", {vo.gems}), 20, 150, {anchorCcp=ccp(0, 0.5), fColor=G_ColorWhite, lbType="center"})
    AddProgramTimer(backSprie, ccp(300, proSy), 101, 102, "", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(backSprie:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(backSprie:getChildByTag(103), "CCProgressTimer")
    timerSprite:setAnchorPoint(ccp(0, 0.5))
    timerSprite:setPosition(160, proSy)
    timerSpriteBg:setAnchorPoint(ccp(0, 0.5))
    timerSpriteBg:setPosition(160, proSy)

    timerLabel:setString(getlocal("ac_qgjz_lb15",{vo.gems%vo.rechargeNum,vo.rechargeNum}))

    proSy=proSy-30
    local descLb=GetTTFLabelWrap(getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(titleW*0.5,proSy)
    -- descLb:setColor(ccc3(211,211,211))
    descLb:setColor(ccc3(140, 143, 176))
    backSprie:addChild(descLb)
    self.descLb=descLb
end

function acQgjzTab1_v4:initMid(cell)
    local vo=acQgjzVoApi:getAcVo()
    local sy=self.tvH-G_is5x(145,95)

    local function callFun()
        self:updateUI()
    end
    self.lList={}
    self.List={}
    for i=1,vo.giftNum do
        local atDialog=acQgjzPageDialog:new(self)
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
    local btnSrcTb = {"newYear_arrow_left.png", "newYear_arrow_right.png"}
    
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,btnSrcTb)
end

function acQgjzTab1_v4:updateUI()
    local vo = acQgjzVoApi:getAcVo()
    if vo ~= nil then
        self.descLb:setString(getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}))
    end
end

function acQgjzTab1_v4:dispose()
    
end
