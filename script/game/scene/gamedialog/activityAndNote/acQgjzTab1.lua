acQgjzTab1=commonDialog:new()

function acQgjzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQgjzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQgjzTab1:initTableView()
    local vo=acQgjzVoApi:getAcVo()

    local titleW=596
    local titleH=353
    local backSprie
    local timeX = titleW*0.5
    if vo and vo.appear and vo.appear>1 and vo.appear ~= 3 then
        backSprie = LuaCCSprite:createWithSpriteFrameName("ac_qgjzBkg_v"..vo.appear..".png",function () end)
        timeX = timeX + 100
    else
        backSprie = LuaCCSprite:createWithSpriteFrameName("ac_qgjzBkg.png",function () end)
    end
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-162))
    self.bgLayer:addChild(backSprie)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,22)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(timeX, titleH - 10)
    backSprie:addChild(timeLb,3)

    local desStr
    local desW,desX = 400,135
    if vo and vo.appear and vo.appear>1 then
        desStr = getlocal("ac_qgjz_tab1_desc_v"..vo.appear)
        desW = desW - 60
        desX = desX + 110
    else
        desStr = getlocal("ac_qgjz_tab1_desc")
    end
    local desLabel,lbss = G_LabelTableView(CCSizeMake(desW,90),desStr,22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(desX, titleH-135))
    backSprie:addChild(desLabel,5)
    lbss:setColor(G_ColorYellow)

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
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 30, titleH - 25))
    backSprie:addChild(menuDesc,1) 

    --------------------------------------------------------

    self.tvH=G_VisibleSizeHeight-335-G_is5x(0,16)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,G_VisibleSizeHeight-320-35),nil)
    self.tv:setPosition(10, 35)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acQgjzTab1:eventHandler(handler,fn,idx,cel)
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

function acQgjzTab1:initTop(backSprie)
    local vo=acQgjzVoApi:getAcVo()
    local titleW=600
    local proSy=self.tvH
    local titleLb = GetTTFLabel(getlocal("ac_qgjz_lb13"), 20)
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setPosition(300,proSy)
    backSprie:addChild(titleLb)

    proSy=proSy-50
    AddProgramTimer(backSprie, ccp(300, proSy), 101, 102, "", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(backSprie:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(backSprie:getChildByTag(103), "CCProgressTimer")
    timerSprite:setScaleX(500 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(25 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(500 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(25 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (500 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (25 / timerSprite:getContentSize().height))

    timerLabel:setString(getlocal("ac_qgjz_lb15",{vo.gems%vo.rechargeNum,vo.rechargeNum}))

    proSy=proSy-35
    local lineSp = CCSprite:createWithSpriteFrameName("new_result_line.png")
    lineSp:setScaleX(600/lineSp:getContentSize().width)
    lineSp:setScaleY(3/lineSp:getContentSize().height)
    lineSp:setPosition(titleW*0.5,proSy)
    backSprie:addChild(lineSp)

    proSy=proSy-30
    local descLb=GetTTFLabelWrap(getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(titleW*0.5,proSy)
    descLb:setColor(ccc3(211,211,211))
    backSprie:addChild(descLb)
    self.descLb=descLb
end

function acQgjzTab1:initMid(cell)
    local vo=acQgjzVoApi:getAcVo()
    local sy=self.tvH-G_is5x(185,135)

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
    
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos)--iconStr = "double11_pic_"..k

    local maskSpHeight=G_VisibleSizeHeight-130
    for k=1,3 do
        local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        leftMaskSp:setAnchorPoint(ccp(0,0))
        leftMaskSp:setPosition(0,38)
        leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
        self.bgLayer:addChild(leftMaskSp,6)

        local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        rightMaskSp:setFlipX(true)
        rightMaskSp:setAnchorPoint(ccp(0,0))
        rightMaskSp:setPosition(G_VisibleSizeWidth-rightMaskSp:getContentSize().width,38)
        rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
        self.bgLayer:addChild(rightMaskSp,6)
    end
end

function acQgjzTab1:updateUI()
    local vo = acQgjzVoApi:getAcVo()
    if vo ~= nil and self.descLb ~= nil then
        self.descLb:setString(getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}))
    end
end

function acQgjzTab1:dispose()
    
end
