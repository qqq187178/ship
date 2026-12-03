acMlqkTab1=commonDialog:new()

function acMlqkTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acMlqkTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acMlqkTab1:initTableView()
    local vo=acMlqkVoApi:getAcVo()
    local acVo=acMlqkVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-160

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local acBkg=CCSprite:create("public/acmlqkBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    acBkg:setAnchorPoint(ccp(0.5,1))
    acBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
    self.bgLayer:addChild(acBkg) 
    self.acBkg=acBkg

    local titleW = G_VisibleSizeWidth-40
    local titleH = 100
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setOpacity(0)
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),22)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH))
    backSprie:addChild(timeTime,3)
    local vo = acMlqkVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,22)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 20)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,50),getlocal("ac_Mlqk_tab1_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 0))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_Mlqk_tab1_info4"),"\n",getlocal("ac_Mlqk_tab1_info3"),"\n",getlocal("ac_Mlqk_tab1_info2"),"\n",getlocal("ac_Mlqk_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 30))
    backSprie:addChild(menuDesc,1) 

    local zhePosTb={ccp(551.5, 64), ccp(523.5, 170), ccp(437.5, 251), ccp(317.5, 280), ccp(204.5, 253), ccp(120.5, 173), ccp(88.5, 63)}
    local posTb={{166.5, 61}, {177.5, 111}, {213.5, 173}, {281.5, 207}, {371, 202.5}, {434, 166.5}, {467, 99.5}}
    self.proSpTb={}
    for i=1,7 do
        local proSp=CCSprite:createWithSpriteFrameName("ac_mlqk_pro"..i..".png")
        proSp:setPosition(posTb[i][1],posTb[i][2])
        proSp:setAnchorPoint(ccp(0.5,0.5))
        acBkg:addChild(proSp,8-i)
        self.proSpTb[i]=proSp
        proSp:setVisible(false)

        local zheLb = GetTTFLabel("-"..vo.discount[8-i].."%",G_getLS(22,16))
        zheLb:setAnchorPoint(ccp(0.5,0.5))
        zheLb:setPosition(zhePosTb[i])
        acBkg:addChild(zheLb,3)
    end
    self.proSpTb[1]:setVisible(true)

    local curZheLb = GetTTFLabel(getlocal("ac_mlqk_lab3",{vo.rebate}),G_getLS(22,16))
    curZheLb:setAnchorPoint(ccp(1,1))
    curZheLb:setPosition(acBkg:getContentSize().width-5,acBkg:getContentSize().height-105)
    acBkg:addChild(curZheLb,3)
    self.curZheLb=curZheLb

    local zhenSp=CCSprite:createWithSpriteFrameName("ac_mlqk_zhen.png")
    zhenSp:setPosition(320.5, 59.5)
    zhenSp:setAnchorPoint(ccp(0.5,0))
    acBkg:addChild(zhenSp)
    self.zhenSp=zhenSp

    local dotSp=CCSprite:createWithSpriteFrameName("ac_mlqk_dot.png")
    dotSp:setPosition(320.5, 59.5)
    dotSp:setAnchorPoint(ccp(0.5,0.5))
    acBkg:addChild(dotSp)

    local nextLb = GetTTFLabel("",G_getLS(22,16))
    nextLb:setAnchorPoint(ccp(0.5,0.5))
    nextLb:setPosition(320, 30)
    acBkg:addChild(nextLb,3)
    self.nextLb=nextLb

    AddProgramTimer(acBkg,ccp(320, 10),11,12,"","ac_mlqk_proBkg.png","ac_mlqk_pro.png",13,1,1)
    local timerSpriteLv=tolua.cast(acBkg:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(0)
    progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local loadingBarBg = tolua.cast(acBkg:getChildByTag(13),"CCSprite")

    self.len=#vo.taskList
    self.tvH=150
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy-acBkg:getContentSize().height-50),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acMlqkTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acMlqkVoApi:getAcVo()
    local sInfo=vo.task[idx+1]
    local curIdx=math.min(sInfo[1]+1,#vo.taskList[idx+1])
    local shopTb=vo.taskList[idx+1][curIdx]

    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_list_bg2.png", CCRect(4, 7, 124, 119), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, cellH))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setPosition(20,5)
    cell:addChild(cellBkg)

    local titleBkg = CCSprite:createWithSpriteFrameName("acjtzksd_titleBkg.png")
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(5,cellH-5)
    cellBkg:addChild(titleBkg)

    local curNum=sInfo[4]
    local maxNum=shopTb.num
    curNum=math.min(curNum,maxNum)
    if shopTb.type=="cj2" then
        curNum=FormatNumber(curNum)
        maxNum=FormatNumber(maxNum)
    -- elseif shopTb.type=="cj" then
    end
    
    local titleLb = GetTTFLabelWrap(getlocal("activity_chunjiepansheng_"..shopTb.type.."_title",{curNum,maxNum}),G_getLS(22,18),CCSizeMake(580,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    if shopTb.type=="gb" then
        titleLb = GetTTFLabelWrap(getlocal("activity_fqdzz_list_gb",{curNum,maxNum}),G_getLS(20,18),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(ccp(10, cellH-10))
    cellBkg:addChild(titleLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local rdTb=FormatItem(shopTb.r,true,true)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(iconW+5)*(k1-1),10)
        cellBkg:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width-10, 5)
        icon:addChild(numLabel)
    end

    local function gotoFun(tag,object)
        if checkTvScroll()==true then
            G_goToDialog(shopTb.type,self.layerNum+1,true)
        end
    end

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.mlqk and self and self.bgLayer then
                G_dadian2("ac_mlqk_"..tag,1)
                acMlqkVoApi:updata(sData.data.mlqk)
                FormatItem2(sData.data.mlqk.r,true,true)
                self:updateUI()
            end
        end
        if checkTvScroll()==true then
            socketHelper:mlqk_reward(tag,realSwitchSubTab)
        end
    end
    local buyItem
    if sInfo[3]==1 then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawFun,idx+1,getlocal("ac_anniversary2_btn_get"),25)
    elseif sInfo[3]==2 then
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",drawFun,idx+1,getlocal("ac_anniversary2_btn_got"),25)
    else
        buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_VisibleSizeWidth-50,15)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBkg:addChild(buyBtn)

    if sInfo[3]==2 then
        buyItem:setEnabled(false)
    end

    for i=1,shopTb.maxNum do
      local picName="acCM_mouse_t1.png"
      if i<=curIdx then
          picName="acCM_mouse_t2.png"
      end
      local picSp=CCSprite:createWithSpriteFrameName(picName)
      cellBkg:addChild(picSp)
      picSp:setAnchorPoint(ccp(0,0))
      local oneW=picSp:getContentSize().width+2
      local tw=oneW*shopTb.maxNum
      local sx=cellBkg:getContentSize().width-80-tw*0.5+2
      picSp:setPosition(sx+oneW*(i-1),80)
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

function acMlqkTab1:updateUI()
    local acVo = acMlqkVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            local curIdx=0
            local nextNum=acVo.energyNeed[1]
            for k,v in pairs(acVo.energyNeed) do
                if acVo.energy>=v then
                    if acVo.energyNeed[k+1] then
                        nextNum=acVo.energyNeed[k+1]
                    else
                        nextNum=acVo.energyNeed[k]
                    end
                    curIdx=k
                    self.proSpTb[k+1]:setVisible(true)
                else
                    self.proSpTb[k+1]:setVisible(false)
                end
            end
            local curNum=math.min(acVo.energy,nextNum)
            if curNum==nextNum then
                self.nextLb:setString(getlocal("ac_mlqk_lab4"))
            else
                self.nextLb:setString(getlocal("ac_redbagback_lb3",{curNum,nextNum}))
            end
            self.curZheLb:setString(getlocal("ac_mlqk_lab3",{acVo.rebate}))

            local percentStr=curNum.."/"..nextNum
            local per=math.min(curNum/nextNum*100,100)
            local timerSpriteLv=tolua.cast(self.acBkg:getChildByTag(11),"CCProgressTimer")
            timerSpriteLv:setPercentage(per)

            self.zhenSp:setRotation(30*curIdx-90)
        end
    end
end

function acMlqkTab1:dispose()
end





