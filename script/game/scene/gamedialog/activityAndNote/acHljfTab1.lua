acHljfTab1 ={}
function acHljfTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.playIdx=1
    self.playNum=0
    self.isPlaying=false
    local vo=acHljfVoApi:getAcVo()
    self.cacheKey="acHljf_selIdx"..playerVoApi:getUid()..vo.et
    return nc;

end

function acHljfTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local function touchLuaSpr()
        self:stopEff(true)
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initTableView()
    return self.bgLayer
end

function acHljfTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/ac_hljf_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0,1))
    bg:setScaleX(600/bg:getContentSize().width)
    bg:setScaleY((G_VisibleSizeHeight-310-30)/bg:getContentSize().height)
    bg:setPosition(20,G_VisibleSizeHeight-310)
    self.bgLayer:addChild(bg)

    self:initShenHe()
    self:initMid()
    self:initTitle()
    self:initBtn()
    self:updateUI()
end

function acHljfTab1:initMid()
    local vo=acHljfVoApi:getAcVo()
    local backSprie = CCSprite:createWithSpriteFrameName("ac_hljf_bkg2.png");
    backSprie:setAnchorPoint(ccp(1,1))
    backSprie:setPosition(G_VisibleSizeWidth-20, G_VisibleSizeHeight-G_is5x(430,350))
    self.bgLayer:addChild(backSprie)
    self.backSprie=backSprie

    local totalLb=GetTTFLabel(getlocal("ac_hljf_lab4",{vo.score}),G_getLS(25,18))
    totalLb:setAnchorPoint(ccp(0,1))
    totalLb:setPosition(25,G_VisibleSizeHeight-320)
    self.bgLayer:addChild(totalLb)
    self.totalLb=totalLb

    local posTb={ccp(100, 172),ccp(209, 172),ccp(318, 172)}
    for i=1,3 do
        local maskSp = CCSprite:createWithSpriteFrameName("ac_hljf_numBkg.png");
        maskSp:setAnchorPoint(ccp(0.5,0.5))
        maskSp:setPosition(posTb[i])
        backSprie:addChild(maskSp)
    end

    self.tvH=145
    self.numH=100
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(320,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0.5))
    self.tv:setPosition(50, 170-self.tvH*0.5+2)
    backSprie:addChild(self.tv)

    self:initSelectBtn(backSprie)

    self.guangSpTb={}
    for i=1,3 do
        local maskSp2 = CCSprite:createWithSpriteFrameName("ac_hljf_mask.png");
        maskSp2:setAnchorPoint(ccp(0.5,0.5))
        maskSp2:setPosition(posTb[i])
        backSprie:addChild(maskSp2,2)

        local guangSp = CCSprite:createWithSpriteFrameName("ac_hljf_kuang.png");
        guangSp:setAnchorPoint(ccp(0.5,0.5))
        guangSp:setPosition(posTb[i])
        backSprie:addChild(guangSp,3)
        self.guangSpTb[i]=guangSp
    end

    local getJFLb=GetTTFLabel(getlocal("ac_hljf_lab5"),G_getLS(25,16))
    getJFLb:setAnchorPoint(ccp(0.5,0.5))
    getJFLb:setPosition(210,338)
    backSprie:addChild(getJFLb)

    self:updateJiFen(0)

    local descBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    descBkg:setContentSize(CCSizeMake(600,40))
    descBkg:setOpacity(200)
    descBkg:setAnchorPoint(ccp(0.5,0))
    descBkg:setPosition(G_VisibleSizeWidth*0.5,G_is5x(230,195))
    self.bgLayer:addChild(descBkg)

    local costNum=vo.cost1[2]-vo.cost1[1]
    local descLb = GetTTFLabelWrap(getlocal("ac_hljf_lab8",{costNum}),G_getLS(20,18),CCSizeMake(590,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setColor(G_ColorYellow)
    descLb:setPosition(descBkg:getContentSize().width*0.5,descBkg:getContentSize().height*0.5)
    descBkg:addChild(descLb)

    --把手
    local hadlerSp = CCSprite:createWithSpriteFrameName("ac_hljf_hander.png");
    hadlerSp:setAnchorPoint(ccp(0.5,0.5))
    hadlerSp:setPosition(460.5,191)
    backSprie:addChild(hadlerSp,3)
    self.hadlerSp=hadlerSp
    
end

function acHljfTab1:updateJiFen(num)
    if self.curJFNumSpTb and self.curJFNumSpTb[1] then
        for k,v in pairs(self.curJFNumSpTb) do
            v:removeFromParentAndCleanup(true)
            v=nil
        end
    end
    self.curJFNumSpTb={}
    local numStr=tostring(num)
    local numLen=string.len(numStr)
    local numTb= {}
    for i=1,numLen do
        table.insert(numTb,string.sub(numStr,i,i))
    end

    local cenX=200
    local cenY=301
    local sx=cenX-#numTb*20*0.5
    for k,v in pairs(numTb) do
        local maskSp = CCSprite:createWithSpriteFrameName("ac_hljf_num"..tostring(tonumber(v)+1)..".png");
        maskSp:setAnchorPoint(ccp(0.5,0.5))
        maskSp:setPosition(sx+k*20,cenY)
        self.backSprie:addChild(maskSp)
        self.curJFNumSpTb[k]=maskSp
    end
end

function acHljfTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(320,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(595,self.tvH))
    backSprie:setAnchorPoint(ccp(0,0));
    backSprie:setPosition(0,0)
    backSprie:setOpacity(0)
    cell:addChild(backSprie)

    if self.numSpTb then
        for k,v in pairs(self.numSpTb) do
            v:removeFromParentAndCleanup(true)
            v=nil
        end 
    end
    self.numSpTb={}

    local numSpW=90
    local numspH=self.numH
    for ii=0,2 do
        local sy=self:getNumSy(ii+1)
        for jj=1,9 do
            local numIdx=ii*9+jj
            local sp = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(10, 10, 1, 1),function()end)
            sp:setContentSize(CCSizeMake(numSpW,numspH))
            sp:setAnchorPoint(ccp(0.5,0.5));
            sp:setPosition((ii+0.5)*numSpW+ii*20+5,numspH*(jj-1)+sy)
            sp:setOpacity(0)
            cell:addChild(sp)
            self.numSpTb[numIdx]=sp

            local numSp = CCSprite:createWithSpriteFrameName("ac_hljf_2num"..(jj+1)..".png");
            numSp:setAnchorPoint(ccp(0.5,0.5));
            numSp:setPosition(numSpW*0.5,numspH*0.5)
            sp:addChild(numSp)
        end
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

function acHljfTab1:getNumSy(idx)
    local vo=acHljfVoApi:getAcVo()
    local curNum=vo.curNumTb[idx]
    local sy=-self.numH*(curNum-1)+self.tvH*0.5
    return sy
end

function acHljfTab1:initTitle()
    local backSprie = CCSprite:createWithSpriteFrameName("ac_hljf_bkg4.png");
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local titleW = G_VisibleSizeWidth-40
    local titileH = backSprie:getContentSize().height

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHljfVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-30,50),getlocal("ac_hljf_tab1_desc"),G_getLS(25,20),kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(15, 40))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        G_dadian2("ac_hljf_3",1)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acHljfTab1:initBtn()
    local vo=acHljfVoApi:getAcVo()

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
        local costIdx
        if selIdx==0 then
            costIdx=1
        else
            costIdx=2
        end

        local isFree=acHljfVoApi:isFree() and 1 or 0
        local num=tag==1 and 0 or 1
        local costNum=0
        if tag==1 then
            costNum=vo.cost1[costIdx]
        else
            costNum=vo.cost2[costIdx]
        end

        if isFree==0 and costNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum,nil)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            local info=sData.data.hljf
            if ret==true and info then
                G_dadian2("ac_hljf_5",1)
                acHljfVoApi:updateData(info)

                local showReward=G_clone(info.r)
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    local costNum=(tag==1 and vo.cost1[costIdx] or vo.cost2[costIdx])
                    playerVoApi:setGems(playerGem-costNum)
                end

                if base.harmonyversion==1  and info.hr then
                    table.insert(showReward,info.hr[1])
                end

                FormatItem2(showReward,true,nil)--添加,不显示
                self.showReward=showReward
                self.tNumTb=info.abc
                self.jfNumTb=info.se

                self:startEff(tag==1 and true or false)
            end
        end
        local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
        local lockNum=vo.curNumTb[selIdx] or 0
        socketHelper:hljf_lottery(isFree,num,selIdx,lockNum,getRawardCallback)
    end 

    local backSprie = CCSprite:createWithSpriteFrameName("ac_hljf_bkg3.png");
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(20, 30))
    self.bgLayer:addChild(backSprie)

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,22,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,40))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel("", 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,22)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,40))
    self.bgLayer:addChild(btn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel("", 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    --history
    -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("ac_common_log.png","ac_common_log.png","ac_common_log.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(1,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(G_VisibleSizeWidth-30,G_VisibleSizeHeight-400))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()-heroInfoItem:getContentSize().width*0.5+15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))
end

function acHljfTab1:initSelectBtn(bkg)
    local vo=acHljfVoApi:getAcVo()
    local btnY=G_is5x(235,210)
    self.checkList={}
    local posTb={ccp(99.5, 27),ccp(208.5, 27),ccp(318.5, 27)}   

    local function setSelect(hd,fn,idx)
        if acHljfVoApi:isFree() then
            return 
        end
        G_dadian2("ac_hljf_4",1)
        local isV=self.checkList[idx]:isVisible()
        local costIdx
        if isV==true then
            costIdx=1
            CCUserDefault:sharedUserDefault():setIntegerForKey(self.cacheKey,0)
        else
            costIdx=2
            CCUserDefault:sharedUserDefault():setIntegerForKey(self.cacheKey,idx)
        end
        for k,v in pairs(self.checkList) do
            v:setVisible(false)
        end
        if costIdx==1 then
            self.checkList[idx]:setVisible(false)
        else
            self.checkList[idx]:setVisible(true)
        end
        self:updateUI()
    end

    local checkGaoji = LuaCCSprite:createWithSpriteFrameName("ac_hljf_check1.png",setSelect)
    checkGaoji:setAnchorPoint(ccp(0.5,0.5))
    checkGaoji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkGaoji:setPosition(posTb[1])
    checkGaoji:setTag(1)
    bkg:addChild(checkGaoji,2)

    checkBtn1 = CCSprite:createWithSpriteFrameName("ac_hljf_check2.png")
    checkBtn1:setPosition(getCenterPoint(checkGaoji))
    checkGaoji:addChild(checkBtn1,1)
    checkBtn1:setVisible(false)
    self.checkList[1]=checkBtn1

    local checkZhongji = LuaCCSprite:createWithSpriteFrameName("ac_hljf_check1.png",setSelect)
    checkZhongji:setAnchorPoint(ccp(0.5,0.5))
    checkZhongji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkZhongji:setPosition(posTb[2])
    checkZhongji:setTag(2)
    bkg:addChild(checkZhongji,2)

    checkBtn2 = CCSprite:createWithSpriteFrameName("ac_hljf_check2.png")
    checkBtn2:setPosition(getCenterPoint(checkZhongji))
    checkZhongji:addChild(checkBtn2,1)
    checkBtn2:setVisible(false)
    self.checkList[2]=checkBtn2

    local checkChuji = LuaCCSprite:createWithSpriteFrameName("ac_hljf_check1.png",setSelect)
    checkChuji:setAnchorPoint(ccp(0.5,0.5))
    checkChuji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkChuji:setPosition(posTb[3])
    checkChuji:setTag(3)
    bkg:addChild(checkChuji,2)

    checkBtn3 = CCSprite:createWithSpriteFrameName("ac_hljf_check2.png")
    checkBtn3:setPosition(getCenterPoint(checkChuji))
    checkChuji:addChild(checkBtn3,1)
    checkBtn3:setVisible(false)
    self.checkList[3]=checkBtn3

    local lockLb = GetTTFLabel(getlocal("ac_hljf_lab6"),G_getLS(25,18))
    lockLb:setAnchorPoint(ccp(0.5,0))
    lockLb:setPosition(checkGaoji:getPositionX()-checkGaoji:getContentSize().width*0.5-90, checkGaoji:getPositionY())
    bkg:addChild(lockLb)

    local selLb = GetTTFLabel(getlocal("ac_hljf_lab7"),G_getLS(22,16))
    selLb:setAnchorPoint(ccp(0.5,1))
    selLb:setColor(G_ColorYellow)
    selLb:setPosition(lockLb:getPositionX(), lockLb:getPositionY())
    bkg:addChild(selLb)
end

function acHljfTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and #v[3]>1 then
                    desc=self.btnLab2
                  else
                    desc=self.btnLab1
                  end

                  local totalNum=0
                  for k,v in pairs(v[3]) do
                      totalNum=totalNum+v
                  end
                  
                  desc=desc..getlocal("ac_hljf_lab3",{totalNum})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[5]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:hljf_getReportLog(callback)
end

function acHljfTab1:initShenHe()
    local vo=acHljfVoApi:getAcVo()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acHljfVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_gsgc_multi",{1})
        self.btnLab2=getlocal("sh_activity_gsgc_multi",{vo.costMul})
        self.shenheLb=getlocal("sh_ac_hljf_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,150))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_hljf_info5",{reward.name}),"\n",getlocal("sh_ac_hljf_info4",{reward.name}),"\n",getlocal("sh_ac_hljf_info3",{reward.name}),"\n",getlocal("sh_ac_hljf_info2",{reward.name}),getlocal("sh_ac_hljf_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_hljf_btn",{1})
        self.btnLab2=getlocal("ac_hljf_btn",{vo.costMul})
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_hljf_tab1_info3"),getlocal("ac_hljf_tab1_info2"),getlocal("ac_hljf_tab1_info1"),"\n"}
    end
end

function acHljfTab1:fastTick()
    if self.isPlaying==true then
        self:playEff()
    end
end

function acHljfTab1:startEff(isOne)
    local vo=acHljfVoApi:getAcVo()
    local function callFun()
        vo.curNumTb=self.tNumTb[self.playIdx]
        local jfNum=self.jfNumTb[self.playIdx]

        self:updateJiFen(jfNum)
        self.isPlaying=true
        self.maxMid=isOne==true and 200 or 60
        self.playNum=1
        self.maxSpeed=20
        self.speedTb={1,1,1}

        local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
        if self.speedTb[selIdx] then
            self.speedTb[selIdx]=0
        end

        if self.touchDialogBg then
            self.touchDialogBg:setPosition(0,0)
        end
    end

    if self.playIdx==1 then
        self.hadlerSp:stopAllActions()
        self.hadlerSp:setPosition(460.5,191)
        local function callfun2()
            callFun()
        end
        local acArr2 = CCArray:create()
        local up=CCMoveBy:create(0.1,CCPointMake(0,60))
        local down=CCMoveBy:create(0.1,CCPointMake(0,-60))
        local callBackFun2 = CCCallFunc:create(callfun2)
        acArr2:addObject(down)
        acArr2:addObject(up)
        acArr2:addObject(callBackFun2)
        local seq2 = CCSequence:create(acArr2)
        self.hadlerSp:runAction(seq2)
    else
        callFun()
    end
end

function acHljfTab1:stopEff(isOver)
    local vo=acHljfVoApi:getAcVo()
    self.isPlaying=false

    local delayNum=0.5
    if isOver and isOver==true then
        delayNum=0
    else
        local numTb=self.tNumTb[self.playIdx]
        if numTb and numTb[1]==numTb[2] and numTb[2]==numTb[3] then
            delayNum=1.5
            self:playBigEff()
        end
    end
    local function callFun()
        if self.tNumTb and self.tNumTb[self.playIdx+1] then
            if isOver and isOver==true then
                vo.curNumTb=G_clone(self.tNumTb[#self.tNumTb])
                self.tNumTb={}
            else
                self.playIdx=self.playIdx+1
                self:startEff(false)
                return
            end
        end
        self:stopBigEff()
        if self.showReward then
            FormatItem2(self.showReward,nil,true)
            self.showReward=nil
        end
        self.playIdx=1
        self.isPlaying=false
        self.playNum=0
        self.maxSpeed=20
        self.speedTb={1,1,1}
        self:updateUI()
        if self.touchDialogBg then
            self.touchDialogBg:stopAllActions()
            self.touchDialogBg:setPosition(ccp(9999,0))
        end
    end
    local acArr = CCArray:create()
    local callBackFun1 = CCCallFunc:create(callFun)
    local delayTime1 = CCDelayTime:create(delayNum)
    acArr:addObject(delayTime1)
    acArr:addObject(callBackFun1)
    local seq = CCSequence:create(acArr)
    self.touchDialogBg:runAction(seq)
end

function acHljfTab1:playEff()
    local vo=acHljfVoApi:getAcVo()

    local function checkStop(ii,jj)
        local sp=self.numSpTb[(ii-1)*9+jj]
        if sp:getPositionY()==self.tvH*0.5 then
            self.speedTb[ii]=0
        end
    end

    local function checkSpeed(ii)
        local curSpeed=self.speedTb[ii]
        local maxSpeed=self.maxSpeed
        local targetNum=vo.curNumTb[ii]
        local isArrive=false

        if curSpeed>=maxSpeed then
            local sp=self.numSpTb[(ii-1)*9+targetNum]
            local spY=sp:getPositionY()
            local moveH=curSpeed*(curSpeed-1)/2+curSpeed--高斯求和公式，减速缓冲带，从最大速度降速到1的距离
            local stY=self.tvH*0.5+moveH
            local endY=stY+22
            if spY>stY and spY<endY then
                isArrive=true
            end
        else
            isArrive=true
        end

        local isMax=self.playNum>self.maxMid
        if isMax and isArrive then
            self.speedTb[ii]=math.max(curSpeed-1,1)
            checkStop(ii,targetNum)
        else
            self.speedTb[ii]=math.min(curSpeed+1,self.maxSpeed)
        end
    end

    local function moveSp(ii,jj)
        local sp=self.numSpTb[(ii-1)*9+jj]
        local speed=self.speedTb[ii]
        sp:setPosition(sp:getPositionX(),sp:getPositionY()-speed)
    end

    local function xunHuan(ii,jj)
        local sp=self.numSpTb[(ii-1)*9+jj]
        local posY=sp:getPositionY()

        if posY<-self.tvH then
            sp:setPosition(sp:getPositionX(),posY+self.numH*9)
        end
    end

    for ii=1,3 do
        if self.speedTb[ii]>0 then
            for jj=1,9 do
                moveSp(ii,jj)
            end
            for kk=1,9 do
                xunHuan(ii,kk)
            end
            checkSpeed(ii)
        end
    end

    self.playNum=self.playNum+1
    if self.speedTb[1]==0 and self.speedTb[2]==0 and self.speedTb[3]==0 then
        self:stopEff()
    end
end

function acHljfTab1:tick()
    local acVo = acHljfVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.isToday~=acHljfVoApi:isFree() then
                self.isToday=acHljfVoApi:isFree()
                self:updateUI()
            end
            if self.isPlayKuang then
                self.playKuangNum=self.playKuangNum+1
                if self.playKuangNum>5 then
                    self.playKuangNum=0
                    self:playKuangEff()
                end
            end
        end
    end
end

function acHljfTab1:checkFreeBtn()
    local vo=acHljfVoApi:getAcVo()
    if self.btnItem1 then
        local costIdx
        local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
        if selIdx==0 then
            costIdx=1
        else
            costIdx=2
        end
        self.costLb1:setString(vo.cost1[costIdx])
        self.costLb2:setString(vo.cost2[costIdx])
        if acHljfVoApi:isFree()==true then
            tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            self.costLb1:setVisible(false)
            self.goldIcon1:setVisible(false)
            self.btnItem2:setEnabled(false)
        else
            tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
            self.goldIcon1:setVisible(true)
            self.costLb1:setVisible(true)
            self.btnItem2:setEnabled(true)
        end
    end
end

function acHljfTab1:playBigEff()
    self:stopBigEff()

    if self.bigEff==nil then
        self.bigEff=CCSprite:createWithSpriteFrameName("ac_hljf_bigEff1.png")
        self.bigEff:setAnchorPoint(ccp(0.5,0.5))
        self.bigEff:setScale(2)
        self.bigEff:setPosition(217,194.5)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        self.bigEff:setBlendFunc(blendFunc)
        self.backSprie:addChild(self.bigEff,20)

        local pzArr1=CCArray:create()
        for kk=1,20 do
            local nameStr="ac_hljf_bigEff"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr1:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr1)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        self.bigEff:runAction(animate)

        local function callFun()
            self:stopBigEff()
        end
        local acArr = CCArray:create()
        local callBackFun1 = CCCallFunc:create(callFun)
        local delayTime1 = CCDelayTime:create(0.07*20)
        acArr:addObject(delayTime1)
        acArr:addObject(callBackFun1)
        local seq = CCSequence:create(acArr)
        self.bigEff:runAction(seq)
    end
end

function acHljfTab1:stopBigEff()
    if self.bigEff~=nil then
        self.bigEff:stopAllActions()
        self.bigEff:removeFromParentAndCleanup(true)
        self.bigEff=nil
    end
end

function acHljfTab1:playKuangEff()
    self:stopKuangEff()

    if self.kuangEff==nil then
        local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
        local kuangSp=self.guangSpTb[selIdx]
        self.kuangEff=CCSprite:createWithSpriteFrameName("ac_hljf_kuangEff0.png")
        self.kuangEff:setAnchorPoint(ccp(0.5,0.5))
        self.kuangEff:setPosition(kuangSp:getContentSize().width*0.5,kuangSp:getContentSize().height*0.5)
        kuangSp:addChild(self.kuangEff)

        local pzArr1=CCArray:create()
        for kk=0,10 do
            local nameStr="ac_hljf_kuangEff"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr1:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr1)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        -- local repeatForever=CCRepeatForever:create(animate)
        self.kuangEff:runAction(animate)
    end
end

function acHljfTab1:stopKuangEff()
    self.playKuangNum=0
    if self.kuangEff~=nil then
        self.kuangEff:stopAllActions()
        self.kuangEff:removeFromParentAndCleanup(true)
        self.kuangEff=nil
    end
end

function acHljfTab1:updateUI()
    local vo = acHljfVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.bgLayer and self.tv then
                local selIdx=CCUserDefault:sharedUserDefault():getIntegerForKey(self.cacheKey) or 0
                self:stopKuangEff()
                if selIdx==0 then
                    self.isPlayKuang=false
                else
                    self.isPlayKuang=true
                end
                self:checkFreeBtn()
                self.tv:reloadData()
                self.totalLb:setString(getlocal("ac_hljf_lab4",{vo.score}))
                for k,v in pairs(self.checkList) do
                    if k==selIdx then
                        v:setVisible(true)
                        self.guangSpTb[k]:setVisible(true)
                    else
                        v:setVisible(false)
                        self.guangSpTb[k]:setVisible(false)
                   end
                end
            end
        end
    end
end

function acHljfTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
