-- 初始活动 重金打造 第二页 换皮过: 特级献礼
acZjdzTab2 ={}
function acZjdzTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    G_ap("public/acBbw/acBbwImages2021")
    return nc
end

function acZjdzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.tickNum=0

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg = CCSprite:create("public/aczjdz_new_bg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(bkg)

    self:initTableView()
    return self.bgLayer
end

function acZjdzTab2:updateUI()
    local acVo = acZjdzVoApi:getAcVo()
    if acVo ~= nil then
        if self.tv then
            self.tv:reloadData()
        end
        local vo=acZjdzVoApi:getAcVo()
        if self.curJFLb then
            if vo.currank<0 then
                self.curJFLb:setString(getlocal("ac_zjdz_tab2_lb1",{vo.s,getlocal("dimensionalWar_out_of_rank")}))
            else
                self.curJFLb:setString(getlocal("ac_zjdz_tab2_lb1",{vo.s,vo.currank}))
            end
            self.btn1:setEnabled(true)
            self.statLb:setVisible(true)
            local tipStr=""
            if acZjdzVoApi:acIsStop()==false then
                tipStr="ac_Hfdz_task_tab2_lb7"
                self.btn1:setEnabled(false)
            else
                if vo.s<vo.rLimit or vo.currank<1 or vo.r==1 then
                    self.btn1:setEnabled(false)
                end
                self.statLb:setVisible(false)
            end
            self.statLb:setString(getlocal(tipStr))
        end
    end
end

function acZjdzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/acBbw/acBbwImages2021")
end

function acZjdzTab2:initTableView()
    self:initTitle()

    local vo=acZjdzVoApi:getAcVo()
    local curJFLb=GetTTFLabelWrap("",G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(1, 0.5))
    curJFLb:setColor(ccc3(254,246,206))
    curJFLb:setPosition(G_VisibleSizeWidth-10, G_VisibleSizeHeight-343)
    self.bgLayer:addChild(curJFLb)
    self.curJFLb=curJFLb

    local backSprie=CCSprite:createWithSpriteFrameName("aczjdz_new_textBg.png")
    backSprie:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-365)
    backSprie:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(backSprie)

    local lb1=GetTTFLabelWrap(getlocal("ac_zjdz_tab2_lb2",{vo.rLimit}),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lb1:setAnchorPoint(ccp(0, 1))
    lb1:setPosition(ccp(25, backSprie:getContentSize().height-10))
    backSprie:addChild(lb1)

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zjdz then
                acZjdzVoApi:updateData(sData.data.zjdz)
                local rdTb=sData.data.zjdz.reward
                FormatItem2(rdTb,true,true)
                self:updateUI()
            end
        end
        socketHelper:zjdz_bigreward(vo.currank,realSwitchSubTab)
    end

    local buyItem=GetButtonItem6("newUI_btn4.png",onClick,getlocal("ac_anniversary2_btn_get"),G_getLS(24,20))
    buyItem:setScale(0.75)
    buyItem:setAnchorPoint(ccp(1,0.5))
    buyItem:setPosition(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(0,0)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(buyBtn)
    self.btn1=buyItem

    local statLb=GetTTFLabel("",20)
    statLb:setAnchorPoint(ccp(0,0))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(25,10)
    backSprie:addChild(statLb)
    self.statLb=statLb

    local lb2=GetTTFLabelWrap(getlocal("ac_zjdz_tab2_lb3"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb2:setAnchorPoint(ccp(0.5, 0.5))
    lb2:setPosition(G_VisibleSizeWidth/2, 15)
    self.bgLayer:addChild(lb2)

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zjdz then
                acZjdzVoApi:updateData(sData.data.zjdz)
                self:updateUI()
            end
        end
        self.tickNum=0
        socketHelper:zjdz_ranklist(realSwitchSubTab)
    end

    local buyItem2=GetButtonItem6("newUI_btn1.png",onClick2,getlocal("activity_nationalDay_tab1_centerBtnLab"),G_getLS(22,18))
    buyItem2:setAnchorPoint(ccp(0.5,0.5))
    buyItem2:setPosition(G_VisibleSizeWidth/2,55)
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(0,0)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(buyBtn2)
    self.btn2=buyItem2
    self.btn2:setEnabled(false)

    local sy=backSprie:getPositionY()-backSprie:getContentSize().height-150

    local titleBkg3 = CCSprite:createWithSpriteFrameName("newUI_titleBkg1.png")
    titleBkg3:setAnchorPoint(ccp(0.5, 0.5))
    titleBkg3:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(titleBkg3)

    local rank_desc_lb = GetTTFLabel(getlocal("mainRank"),24)
    rank_desc_lb:setAnchorPoint(ccp(0.5,0.5))
    rank_desc_lb:setPosition(ccp(G_VisibleSizeWidth*0.5, titleBkg3:getPositionY()))
    self.bgLayer:addChild(rank_desc_lb,3)

    self.cellLen=self:getRankLength()
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,95))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv,2)

    self:updateUI()
end

function acZjdzTab2:getRankLength()
    local num = 10
    local vo=acZjdzVoApi:getAcVo()
    if vo and vo.section then
        num = vo.section[#vo.section][2]
    end
    return num
end

function acZjdzTab2:initTitle()
    local titleW = 400
    local titileH = 180
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(1,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(G_VisibleSizeWidth-20, G_VisibleSizeHeight-145)
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("ac_wsjkh_time_lb3"),23)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acZjdzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,23)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW,105),getlocal("ac_zjdz_desc_tab2"),G_getLS(20,16),kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(0, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local rewardTip = self:getRankRewardStr()
        local tabStr ={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_zjdz_tab2_info3"),"\n",getlocal("ac_zjdz_tab2_info2",{vo.rLimit,vo.section[#vo.section][2]}),"\n",getlocal("ac_zjdz_tab2_info1",{vo.rLimit}),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 30, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acZjdzTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_VisibleSizeWidth,115)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=107
    local backSprie
    if idx < 3 then
        backSprie = CCSprite:createWithSpriteFrameName("ac_bbw_rank_bkg"..(idx+1)..".png")
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(49, 16, 2, 2),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-27,cH))
    end
    backSprie:setPosition(G_VisibleSizeWidth/2,115/2)
    cell:addChild(backSprie)

    
    
    local vo=acZjdzVoApi:getAcVo()
    local cfg=vo.ranklist[idx+1]
    local bkgW=backSprie:getContentSize().width

    local titleBkg2 = CCSprite:createWithSpriteFrameName("common_rank"..(idx < 3 and (idx+1) or 4).."Icon.png")
    titleBkg2:setPosition(60, backSprie:getContentSize().height/2)
    backSprie:addChild(titleBkg2)

    if (idx+1)>3 then
        titleBkg2:setRotation(180)
        local rankLb=GetTTFLabel(idx+1,24)
        rankLb:setPosition(60, backSprie:getContentSize().height/2)
        backSprie:addChild(rankLb)
    end

    local nameStr,jifenStr = getlocal("killRace_rank_no_player"),nil
    if cfg then
        if cfg.nickname and cfg.zoneid then
            nameStr = cfg.nickname..getlocal("ac_yurenjie_lab14",{cfg.zoneid})
        end
        if cfg.score then
            jifenStr = getlocal("ac_Hfdz_task_tab2_lb5",{cfg.score})
        end
    end

    local nameLb=GetTTFLabel(nameStr,G_getLS(20,16))
    nameLb:setAnchorPoint(ccp(0, 1))
    nameLb:setPosition(120,backSprie:getContentSize().height-5)
    backSprie:addChild(nameLb)

    if jifenStr then
        local jifenLb=GetTTFLabel(jifenStr,G_getLS(20,16))
        jifenLb:setAnchorPoint(ccp(1, 1))
        jifenLb:setPosition(backSprie:getContentSize().width-25,nameLb:getPositionY())
        backSprie:addChild(jifenLb)
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=self:getRankRd(idx+1)
    local itemTb = FormatItem(rd,true,true)
    for k2,v2 in pairs(itemTb) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,60,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(120+(k2-1)*70,10)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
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

function acZjdzTab2:tick()
    if acZjdzVoApi:acIsStop()==false then
        self.tickNum=self.tickNum+1
        if self.tickNum>5 then
            self.btn2:setEnabled(true)
        else
            self.btn2:setEnabled(false)
        end
    else
        self.btn2:setEnabled(false)
    end
end

function acZjdzTab2:getRankRewardStr()
    local vo=acZjdzVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rank[k])
        for k,v in pairs(award) do
            local nameStr=v.name
            if k==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v.num
            else
                awardStr = awardStr..nameStr .. " x" .. v.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n"
    end
    return rewardStr
end

function acZjdzTab2:getRankRd(rankNum)
    local vo=acZjdzVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.rank[k] or {}
            end
        end
    end
    return {}
end

