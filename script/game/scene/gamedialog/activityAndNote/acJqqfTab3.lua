acJqqfTab3 ={}
function acJqqfTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJqqfTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJqqfTab3:initTableView()
    self:initTitle()
end

function acJqqfTab3:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acJqqfVoApi:getAcVo()
    if vo then
      local timeStr=acJqqfVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jqqf_tab3_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_jqqf_tab3_info2"),"\n",getlocal("ac_jqqf_tab3_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    local iconW=50
    local item=FormatItem( {jqqf={{jqqf_a1=1},{jqqf_a2=1}}} )
    local icon1 = LuaCCSprite:createWithSpriteFrameName(item[1].pic,function()end)
    icon1:setAnchorPoint(ccp(0, 0.5))
    icon1:setScale(0.5)
    icon1:setPosition(G_VisibleSizeWidth*0.2,G_VisibleSizeHeight-340)
    self.bgLayer:addChild(icon1)
    
    local numLabel1 = GetTTFLabel("x"..FormatNumber(item[1].num), 22)
    numLabel1:setAnchorPoint(ccp(0, 0.5))
    numLabel1:setPosition(icon1:getPositionX()+iconW,icon1:getPositionY())
    self.bgLayer:addChild(numLabel1)
    self.jfLb1=numLabel1

    local icon2 = LuaCCSprite:createWithSpriteFrameName(item[2].pic,function()end)
    icon2:setAnchorPoint(ccp(0, 0.5))
    icon2:setScale(0.5)
    icon2:setPosition(G_VisibleSizeWidth*0.6,G_VisibleSizeHeight-340)
    self.bgLayer:addChild(icon2)
    
    local numLabel2 = GetTTFLabel("x"..FormatNumber(item[2].num), 22)
    numLabel2:setAnchorPoint(ccp(0, 0.5))
    numLabel2:setPosition(icon2:getPositionX()+iconW,icon2:getPositionY())
    self.bgLayer:addChild(numLabel2)
    self.jfLb2=numLabel2

    self.tvLen=#vo.shopList
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-400),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acJqqfTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJqqfVoApi:getAcVo()
    local shopTb=vo.shopList[idx+1]
    local reward = FormatItem(shopTb.r,true,true)[1]

    local cellH=145
    local bkg1
    if vo and vo.appear and vo.appear > 1 then
        bkg1=LuaCCScale9Sprite:createWithSpriteFrameName("acjjqf_list_bg.png",CCRect(12, 12, 96, 96),function () end)
    else
        bkg1=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(20, 20, 2, 2),function ()end)
    end
    bkg1:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,cellH))
    bkg1:setAnchorPoint(ccp(0,0))
    bkg1:setPosition(ccp(20,0))
    cell:addChild(bkg1)

    local picIcon,scale =G_getItemIcon(reward,80,true,self.layerNum,function()end)
    picIcon:setAnchorPoint(ccp(0,0.5))
    picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon:setPosition(30,cellH*0.5)
    cell:addChild(picIcon)
    local iconNum = reward.num
    local iconLabel = GetTTFLabel("x"..iconNum,25)
    iconLabel:setAnchorPoint(ccp(1,0))
    iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
    picIcon:addChild(iconLabel,1)
    iconLabel:setScale(1/scale)

    local fsize=G_getLS(22,16)
    local nameStr=reward.name..getlocal("ac_allianceshare_lab11",{shopTb.limit-(vo.shop[idx+1] or 0),shopTb.limit})
    local titleLb1 =GetTTFLabelWrap(nameStr,fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb1:setAnchorPoint(ccp(0,0.5))
    titleLb1:setPosition(120, cellH*0.7)
    titleLb1:setColor(ccc3(101,227,254))
    cell:addChild(titleLb1)

    local descLb1 =GetTTFLabelWrap(getlocal(reward.desc),fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0,0.5))
    descLb1:setPosition(120, cellH*0.35)
    cell:addChild(descLb1)

    ---------------

    local sy1=cellH*0.8
    local sy2=cellH*0.6
    if shopTb.num1==0 or shopTb.num2==0 then
        sy1=cellH*0.6
        sy2=cellH*0.6
    end

    if shopTb.num1>0 then
        local award=FormatItem( {jqqf={{jqqf_a1=1}}} )[1]
        local qiuPiaoSp = LuaCCSprite:createWithSpriteFrameName(award.pic,function()end)
        qiuPiaoSp:setScale(0.35)
        qiuPiaoSp:setAnchorPoint(ccp(1,0.5))
        qiuPiaoSp:setPosition(ccp(G_VisibleSizeWidth-100,sy1))
        cell:addChild(qiuPiaoSp)

        local hasLb = GetTTFLabel(shopTb.num1,22)
        hasLb:setAnchorPoint(ccp(0,0.5))
        hasLb:setPosition(ccp(qiuPiaoSp:getPositionX(), qiuPiaoSp:getPositionY()))
        cell:addChild(hasLb)

        if vo.jqqf_a1<shopTb.num1 then
            hasLb:setColor(G_ColorRed)
        end
    end

    if shopTb.num2>0 then
        local award2=FormatItem( {jqqf={{jqqf_a2=1}}} )[1]
        local qiuPiaoSp2 = LuaCCSprite:createWithSpriteFrameName(award2.pic,function()end)
        qiuPiaoSp2:setScale(0.35)
        qiuPiaoSp2:setAnchorPoint(ccp(1,0.5))
        qiuPiaoSp2:setPosition(ccp(G_VisibleSizeWidth-100,sy2))
        cell:addChild(qiuPiaoSp2)

        local hasLb2 = GetTTFLabel(shopTb.num2,22)
        hasLb2:setAnchorPoint(ccp(0,0.5))
        hasLb2:setPosition(ccp(qiuPiaoSp2:getPositionX(), qiuPiaoSp2:getPositionY()))
        cell:addChild(hasLb2)

        if vo.jqqf_a2<shopTb.num2 then
            hasLb2:setColor(G_ColorRed)
        end
    end

    local function buyHandler(tag)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            local vo=acJqqfVoApi:getAcVo()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jqqf then
                    acJqqfVoApi:updata(sData.data.jqqf) 
                    FormatItem2(sData.data.jqqf.reward,true,true)
                    self:daDian(tag)
                    self:updateUI()
                end
            end
            socketHelper:jqqf_shop(tag,1,realSwitchSubTab)
        end
    end
    local buyItem
    local btnY
    if vo and vo.appear and vo.appear > 1 then
        buyItem=GetButtonItem("ac_hzdl_btn1.png","ac_hzdl_btn2.png","ac_hzdl_btn2.png",buyHandler,idx+1,getlocal("activity_loversDay_tab2"),G_getLS(20,18))
        btnY = 25
    else
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",buyHandler,idx+1,getlocal("activity_loversDay_tab2"),25)
        buyItem:setScale(0.8)
        btnY = 10
    end
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-40,btnY))
    cell:addChild(buyBtn)

    local dnum=shopTb.limit-(vo.shop[idx+1] or 0)
    if vo.jqqf_a1<shopTb.num1 or vo.jqqf_a2<shopTb.num2 or dnum<1 then
        buyItem:setEnabled(false)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acJqqfTab3:updateUI()
    if self.tv then
        local vo=acJqqfVoApi:getAcVo()

        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.jfLb1:setString(vo.jqqf_a1)
        self.jfLb2:setString(vo.jqqf_a2)
    end
end

function acJqqfTab3:daDian(type)
    local events={}
    local oneKey="ac_jinqiuqifu_c"..type
    events[oneKey]={type=2,value=1}
    G_dadian(events)
end

function acJqqfTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
