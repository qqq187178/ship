acBsmzTab1 ={}
function acBsmzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneCommonImage.plist")
    return nc;

end

function acBsmzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBsmzTab1:initTableView()
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22))
    endLab:setAnchorPoint(ccp(0.5,0.5))
    endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(endLab)

    local function clkFun()
        self:stopEff()
    end
    local tbg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),clkFun)
    tbg2:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    tbg2:setContentSize(rect)
    tbg2:setOpacity(0)
    tbg2:setAnchorPoint(ccp(0,0))
    tbg2:setPosition(ccp(9999,0))
    self.bgLayer:addChild(tbg2,20)
    self.tbg2=tbg2

    local vo=acBsmzVoApi:getAcVo()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local mainBgSp = CCSprite:create("public/acJewelfactoryBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBgSp:setAnchorPoint(ccp(0.5,1))
    mainBgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-290))
    self.bgLayer:addChild(mainBgSp)
    self.mainBgSp=mainBgSp

    local addy=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        addy=30
        mainBgSp:setScaleY(1.2)
        mainBgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-310))
    end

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
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,G_VisibleSizeHeight-400-addy))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    local function rewardShowHandler()
        local vo=acBsmzVoApi:getAcVo()
        local award=vo.showList1
        local award2=vo.showList2
        local titleStr=getlocal("ac_bsmz_lb1")
        local titleStr2=getlocal("ac_bsmz_lb2")
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2)
    end
    local rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    rewardShowBtn:setScale(0.6)
    rewardShowBtn:setAnchorPoint(ccp(0.5,0))
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardShowMenu:setPosition(ccp(G_VisibleSizeWidth-65,heroMenu:getPositionY()))
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),G_getLS(20,16),CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardShowLb:setPosition(G_VisibleSizeWidth-70,rewardShowMenu:getPositionY())
    rewardShowLb:setAnchorPoint(ccp(0.5,1))
    rewardShowLb:setColor(ccc3(12,255,0))
    self.bgLayer:addChild(rewardShowLb)

    local midBkg =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    midBkg:setAnchorPoint(ccp(0.5,0.5))
    midBkg:setContentSize(CCSizeMake(400,100))
    midBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-370-addy))
    self.bgLayer:addChild(midBkg)

    local midW=midBkg:getContentSize().width
    local midH=midBkg:getContentSize().height
    local lb1 = GetTTFLabelWrap(getlocal("ac_bsmz_lb7"),G_getLS(20,18),CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setColor(ccc3(227,139,105))
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setPosition(ccp(midW*0.5, midH*0.7))
    midBkg:addChild(lb1)

    local lb2 = GetTTFLabel(getlocal("ac_bsmz_lb5",{vo.jf}),22)
    lb2:setAnchorPoint(ccp(0.5,0.5))
    lb2:setPosition(ccp(midW*0.5, midH*0.2))
    self.jfLb=lb2
    midBkg:addChild(lb2)

    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:updateUI()
end


function acBsmzTab1:recordHandler()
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
                  local desc1=v[3]==1 and self.btnLab1 or self.btnLab2
                  local desc2=getlocal("ac_bsmz_lb4",{v[5]})
                  desc=desc1..desc2
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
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
    socketHelper:bsmz_getReportLog(callback)
end

function acBsmzTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acBsmzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt-86400)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel,lb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_bsmz_tab1_desc"),25,kCCTextAlignmentLeft)
    lb:setColor(G_ColorYellowPro)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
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

    self.bsStrTb={
                "alien_stone_icon_1_4.png",
                "alien_stone_icon_2_4.png",
                "alien_stone_icon_3_4.png",
                "alien_stone_icon_4_4.png",
                "alien_stone_icon_5_4.png",
                "alien_stone_icon_6_4.png",
                }
    local tvSy=220
    if G_isIphone5() or G_isIphoneX() then
        tvSy=300
    end
    self.cellH=300
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.cellH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,tvSy))
    self.bgLayer:addChild(self.tv,3)
end

function acBsmzTab1:initBtn()
    local vo=acBsmzVoApi:getAcVo()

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

        local cost
        local num
        if tag==1 then
            cost = vo.cost1
            num = 1
        elseif tag==2 then
            cost = vo.cost2
            num=10
        else
            cost=0
            num=0
        end
        if cost>playerVoApi:getGems() and acBsmzVoApi:isFree()==false then
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
            return
        end
        local isFree = 1
        if acBsmzVoApi:isFree()==false then
            isFree = 0
        end

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                if sData and sData.data and sData.data.bsmz then
                    acBsmzVoApi:updateData(sData.data.bsmz)
                end

                if sData and sData.data and sData.data.bsmz then
                    local showReward=G_clone(sData.data.bsmz.reward)
                    if base.harmonyversion==1  and sData.data.bsmz.hReward then
                        table.insert(showReward,sData.data.bsmz.hReward[1])
                    end

                    -- FormatItem2(showReward,true,false)--添加,不显示
                    self.showReward=showReward
                    self.result=sData.data.bsmz.result
                    -- self.showReward2=G_clone(sData.data.bsmz.reward)
                    self:playEff(num==1 and 1 or 25)
                    -- FormatItem2(showReward,true,true)

                end
            end
        end
        if tag==1 then
            self:daDian(1)
        else
            self:daDian(2)
        end
        socketHelper:bsmz_lottery(isFree,num,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,G_getLS(25,20),11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,35))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=12
    local cost1=vo.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,G_getLS(25,20))
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,35))
    self.bgLayer:addChild(btn2)

    local cost2=vo.cost2
    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
end

function acBsmzTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acBsmzVoApi:getAcVo()
    -- local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function () end)
    -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH))
    -- backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    -- backSprie:setAnchorPoint(ccp(0.5,0))
    -- backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    -- cell:addChild(backSprie)

    local lsx=150
    local lsy=0
    self.quanTb={}
    for l1=1,3 do
        local lSp=LuaCCScale9Sprite:createWithSpriteFrameName("ac_bsmz_quan.png",CCRect(50, 50, 1, 1),function () end)
        lSp:setContentSize(CCSizeMake(310,100))
        lSp:setPosition(ccp(lsx-5,lsy+(l1-1)*100))
        lSp:setAnchorPoint(ccp(0,0))
        cell:addChild(lSp,5)
        self.quanTb[4-l1]=lSp
        lSp:setVisible(false)
    end

    for l2=1,3 do
        local lSp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function () end)
        lSp:setContentSize(CCSizeMake(100,300))
        lSp:setPosition(ccp(lsx+(l2-1)*100,lsy))
        lSp:setAnchorPoint(ccp(0,0))
        cell:addChild(lSp)
    end
    if self.picTb then
        for f1=1,3 do
           local ftb=self.picTb
           if ftb[1][f1]==ftb[2][f1] and ftb[1][f1]==ftb[3][f1] then
                self.quanTb[f1]:setVisible(true)
            else
                self.quanTb[f1]:setVisible(false)
            end
        end
    end

    self.bsIconTb={}
    for kk=1,3 do
        self.bsIconTb[kk]={}
        for k2,v2 in pairs(self.bsStrTb) do
            local picStr=v2
            if self.picTb then
                if k2==2 then
                    picStr=self.picTb[kk][3]
                elseif k2==3 then
                    picStr=self.picTb[kk][2]
                elseif k2==4 then
                    picStr=self.picTb[kk][1]
                end
            end
            local bsIcon = LuaCCSprite:createWithSpriteFrameName(picStr,function()end)
            bsIcon:setAnchorPoint(ccp(0,0))
            bsIcon:setPosition(ccp(50+100*kk,(k2-1)*bsIcon:getContentSize().height-100))
            cell:addChild(bsIcon)
            self.bsIconTb[kk][k2]=bsIcon

            -- local numLb=GetTTFLabel(k2,35)
            -- numLb:setAnchorPoint(ccp(1,0))
            -- numLb:setPosition(bsIcon:getContentSize().width-5,0)
            -- bsIcon:addChild(numLb)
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

function acBsmzTab1:getPicTb()
    local function getIdx(ix)
        local tb={1,2,3,4,5,6}
        for k,v in pairs(tb) do
            if v==ix then
                table.remove(tb,k)
            end
        end
        local ix2=math.random(1,5)
        return tb[ix2]
    end
    local function xxx(tb,ix)
        for k,v in pairs(tb) do
            if v==ix then
                table.remove(tb,k)
            end
        end
    end
    local data=self.result[1][2]
    local firstIxTb={}
    for ii=1,3 do
        firstIxTb[ii]={}
        for jj=1,3 do
            if data[jj] then
                firstIxTb[ii][jj]=data[jj]
            else
                if ii==2 then
                    firstIxTb[ii][jj]=getIdx(firstIxTb[1][jj])
                else
                    firstIxTb[ii][jj]=math.random(1,6)
                end
            end
        end
    end

    if #data<1 then
        if firstIxTb[1][1]==firstIxTb[2][1]==firstIxTb[3][1] then
            local mix=firstIxTb[3][1]
            firstIxTb[3][1]=firstIxTb[3][2]
            firstIxTb[3][2]=mix
        end
    end
    if #data<2 then
        if firstIxTb[1][2]==firstIxTb[2][2]==firstIxTb[3][2] then
            local mix=firstIxTb[3][2]
            firstIxTb[3][2]=firstIxTb[3][3]
            firstIxTb[3][3]=mix
        end
    end
    if #data<3 then
        if firstIxTb[1][3]==firstIxTb[2][3]==firstIxTb[3][3] then
            local rtd={1,2,3,4,5,6}
            xxx(rtd,firstIxTb[1][1])
            xxx(rtd,firstIxTb[1][2])
            xxx(rtd,firstIxTb[1][3])
            firstIxTb[3][3]=rtd[math.random(1,3)]
        end
    end

    for b1=1,3 do
        if firstIxTb[b1][1]==firstIxTb[b1][2] and firstIxTb[b1][1]==firstIxTb[b1][3] then
            local rtd={1,2,3,4,5,6}
            xxx(rtd,firstIxTb[b1][1])
            xxx(rtd,firstIxTb[b1][2])
            xxx(rtd,firstIxTb[b1][3])
            firstIxTb[b1][3]=rtd[math.random(1,3)]
        end
    end

    local picTb={}
    for k1,v1 in pairs(firstIxTb) do
        picTb[k1]={}
        for k2,v2 in pairs(v1) do
            picTb[k1][k2]="alien_stone_icon_"..v2.."_4.png"
        end
    end
    return picTb
end

function acBsmzTab1:playEff(speed)
    self.picTb=self:getPicTb()
    self.tidxTb={}
    self.speedTb={0,0,0}
    self.speedStep=speed
    self.targetIdx=0
    self.isPlay1=true
    self.isPlay2=true
    self.isPlay3=true
    self.tbg2:setPosition(0,0)
    if self.quanTb[1] then
        self.quanTb[1]:setVisible(false)
        self.quanTb[2]:setVisible(false)
        self.quanTb[3]:setVisible(false)
    end
end

function acBsmzTab1:stopEff()
    self.isPlay1=false
    self.isPlay2=false
    self.isPlay3=false
    self.tv:reloadData()
    self.tbg2:setPosition(9999,0)
    self.bgLayer:stopAllActions()

    FormatItem2(self.showReward,true,true)
    self:updateUI()
end

function acBsmzTab1:resetNT(k1,v1)
    if self.tidxTb[k1]==nil then
        local tidx=nil
        for k2,v2 in pairs(v1) do
            local py=v2:getPositionY()
            if py<=0 and py>-100 and self.speedStep<0 then
                tidx=k2+1
                break
            end
        end

        if tidx==nil then
            do return end
        end

        local picTb=self.picTb[k1]
        local t1=tidx-1
        local t2=tidx-2
        local t3=tidx-3
        if t1==0 then
            t1=6
        end
        if t2==0 then
            t2=6
        elseif t2==-1 then
            t2=5
        end
        if t3==0 then
            t3=6
        elseif t3==-1 then
            t3=5
        elseif t3==-2 then
            t3=4
        end
        local sp1=v1[t1]
        sp1:setOpacity(0)
        local bsIcon = LuaCCSprite:createWithSpriteFrameName(picTb[1],function()end)
        bsIcon:setAnchorPoint(ccp(0,0))
        bsIcon:setPosition(0,0)
        sp1:addChild(bsIcon)

        local sp2=v1[t2]
        sp2:setOpacity(0)
        local bsIcon2 = LuaCCSprite:createWithSpriteFrameName(picTb[2],function()end)
        bsIcon2:setAnchorPoint(ccp(0,0))
        bsIcon2:setPosition(0,0)
        sp2:addChild(bsIcon2)

        local sp3=v1[t3]
        sp3:setOpacity(0)
        local bsIcon3 = LuaCCSprite:createWithSpriteFrameName(picTb[3],function()end)
        bsIcon3:setAnchorPoint(ccp(0,0))
        bsIcon3:setPosition(0,0)
        sp3:addChild(bsIcon3)

        sp2:setPosition(sp3:getPositionX(),sp1:getPositionY()-100)
        sp3:setPosition(sp3:getPositionX(),sp2:getPositionY()-100)

        self.tidxTb[k1]=t3
    end
end

function acBsmzTab1:checkTA(k1,v1)
    local tix=self.tidxTb[k1]
    if tix and v1[tix] then
        local py=v1[tix]:getPositionY()
        if py>=0 then
            self["isPlay"..k1]=false
        end
    end
    if self.isPlay1==false and self.isPlay2==false and self.isPlay3==false then
        if math.abs(self.speedStep)==1 then
            self:stopEff()
        else
            if #self.result>1 then
                self.tv:reloadData()
                table.remove(self.result,1)
                local function require13()
                    self:playEff(25)
                end
                local delay= CCDelayTime:create(0.3)
                local callFunc=CCCallFunc:create(require13)
                local seq=CCSequence:createWithTwoActions(delay,callFunc)
                self.bgLayer:runAction(seq)
            else
                self:stopEff()
            end
        end
    end
end

function acBsmzTab1:fastTick()
    if self.isPlay1 or self.isPlay2 or self.isPlay3 then
        for k1,v1 in pairs(self.bsIconTb) do--3
            local function run()
                self.speedTb[k1]=self.speedTb[k1]+self.speedStep
                if self.speedTb[k1]>100 then
                    self.speedStep=-1*self.speedStep
                elseif self["isPlay"..k1]==false then
                    self.speedTb[k1]=0
                    do return end
                elseif self.speedTb[k1]<=18 then
                    --todo reset next three
                    self:resetNT(k1,v1)
                    if self.speedTb[k1]<=math.abs(self.speedStep) then
                        self.speedTb[k1]=math.abs(self.speedStep)
                        --todo check third arrive
                        self:checkTA(k1,v1)
                        if self["isPlay"..k1]==false then
                            do return end
                        end
                    end
                end
                for k2,v2 in pairs(v1) do
                    local px=v2:getPositionX()
                    local py=v2:getPositionY()
                    local nextSp=v1[k2+1] or v1[1]
                    if py>=400 then
                        py=nextSp:getPositionY()-100
                    else
                        py=py+self.speedTb[k1]
                    end
                    v2:setPosition(px,py)
                end
            end
            if k1==1 then
                run()
            elseif k1==2 and (self.speedTb[1]>10 or self.speedStep<0) then
                run()
            elseif k1==3 and (self.speedTb[2]>10 or self.speedStep<0) then
                run()
            end
        end
    end
end

function acBsmzTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acBsmzVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_xpzp_multi",{1})
        self.btnLab2=getlocal("sh_activity_xpzp_multi",{10})
        self.shenheLb=getlocal("sh_ac_bsmz_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_bsmz_tab1_info3"),"\n",getlocal("sh_ac_bsmz_tab1_info2",{reward.name}),getlocal("sh_ac_bsmz_tab1_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_bsmz_btn1",{1})
        self.btnLab2=getlocal("ac_bsmz_btn1",{10})
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_bsmz_tab1_info3"),getlocal("ac_bsmz_tab1_info2"),getlocal("ac_bsmz_tab1_info1"),"\n"}
    end
end

function acBsmzTab1:updateUI()
    local vo = acBsmzVoApi:getAcVo()
    local acVo = acBsmzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        else
            print("xxxx.....1",self.btnItem1)
            if self.btnItem1 then
                self.jfLb:setString(getlocal("ac_bsmz_lb5",{vo.jf}))
                print("xxxx.....2",acBsmzVoApi:isFree(),acBsmzVoApi:acIsStop())
                if acBsmzVoApi:isFree()==true then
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
                if acBsmzVoApi:acIsStop()==true then
                    self.touchDialogBg:setPosition(0,0)
                else
                    self.touchDialogBg:setPosition(9999,0)
                end
            end
        end
    end
end

function acBsmzTab1:daDian(type)
    -- 抽奖的次数。（ac_baoshimofang_1）
    -- 攒齐宝石的次数（ac_baoshimofang_2）
    local events={}
    events["ac_baoshimofang_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

function acBsmzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
