acNationalday2018Tab3 ={}
function acNationalday2018Tab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acNationalday2018Tab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acNationalday2018Tab3:initTableView()
    self:initTitle()
end

function acNationalday2018Tab3:initTitle()
    local vo=acNationalday2018VoApi:getAcVo()

    local bkgSp = LuaCCSprite:createWithSpriteFrameName("acNationalday2018_bkg6.png",function()end)
    bkgSp:setAnchorPoint(ccp(0.5,0))
    bkgSp:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.2)
    bkgSp:setScale(1.4)
    self.bgLayer:addChild(bkgSp)

    local function callBack2(...)
      return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth,250),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,G_VisibleSizeHeight-160-250))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2,2)

    self.cellLen=SizeOfTable(vo.rankingList or {})
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-450),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    self:refresh()
end

function acNationalday2018Tab3:initTop(backSprie)
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    bkg:setContentSize(CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height))
    bkg:setPosition(0,35)
    bkg:setOpacity(0)
    bkg:setTouchPriority(-(self.layerNum-1)*20-3)
    bkg:setAnchorPoint(ccp(0, 0))
    backSprie:addChild(bkg)

    local vo=acNationalday2018VoApi:getAcVo()
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    local acPoint=vo.score1
    local cfg=vo.groupList

    local percentStr=""
    local totalNum = cfg[SizeOfTable(cfg)].num
    local per=math.min(acPoint/totalNum*100,100)
    AddProgramTimer(bkg,ccp(bkgW*0.5-20,20),11,12,percentStr,"openYear_progress_bkg.png","openYear_progress.png",13,1,1)
    local timerSpriteLv=bkg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local timerSpriteBg=bkg:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local totalWidth=timerSpriteBg:getContentSize().width
    local totalHeight=timerSpriteBg:getContentSize().height
    local appear = acNationalday2018VoApi:getAppear()
    -- 每一段进度值
    for k,v in pairs(cfg) do
        local sx = v.num/totalNum*totalWidth
        local keDuSp=LuaCCSprite:createWithSpriteFrameName("openYear_progress_kedu.png",function()end)
        keDuSp:setPosition(sx,12)
        timerSpriteLv:addChild(keDuSp,3)

        local keDuLb=GetTTFLabel(v.num,22)
        keDuLb:setAnchorPoint(ccp(0.5,1))
        keDuLb:setPosition(sx,0)
        timerSpriteLv:addChild(keDuLb)

        -- flag 1 未达成 2 可领取 3 已领取
        local flag=acNationalday2018VoApi:getLuckState(k)

        local function clickBoxHandler( ... )
            local titleStr=getlocal("activity_openyear_baoxiang" .. k)
            if flag~=2 then
                local reward=vo.groupList[k].r
                local titleColor
                if k==1 then
                    titleColor=G_ColorWhite
                elseif k==2 then
                    titleColor=G_ColorGreen
                elseif k==3 then
                    titleColor=G_ColorBlue
                elseif k==4 then
                    titleColor=G_ColorPurple
                elseif k==5 then
                    titleColor=G_ColorOrange
                end
                local desStr=getlocal("activity_openyear_allreward_des")

                require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalday2018RankDialog"
                local height=540
                local tvHeight=250
                local rewardTb=FormatItem(reward,true,true)
                if SizeOfTable(rewardTb)<5 then
                    height=height-125
                    tvHeight=125
                end
                acNationalday2018RankDialog:showOpenyearRewardDialog("TankInforPanel.png",CCSizeMake(550,height),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,{reward},titleStr,desStr,tvHeight,titleColor,btnStr,btnCall)
            else
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
                        acNationalday2018VoApi:update(sData.data.nationalday2018)
                        FormatItem2(sData.data.nationalday2018.reward,true,true)
                        self:refresh()
                        self:daDian(5)
                    end
                end
                socketHelper:nationalday2018_zfreward(k,realSwitchSubTab)
            end
        end

        local boxSp
        if appear > 1 then
            boxSp=LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..math.min(k,5)..".png",clickBoxHandler)
            boxSp:setPosition(sx,totalHeight+35)
        else
            boxSp=LuaCCSprite:createWithSpriteFrameName("openYear_progress_box.png",clickBoxHandler)
            boxSp:setPosition(sx,totalHeight+45)
        end
        boxSp:setTouchPriority(-(self.layerNum-1)*20-4)
        timerSpriteLv:addChild(boxSp,3)
        boxSp:setScale(0.8)

        if flag==2 then
            local lightEff = CCParticleSystemQuad:create("public/btnParticle/lotteryLightParticle.plist")
            -- lightEff.positionType=kCCPositionTypeFree
            lightEff:setPositionType(kCCPositionTypeGrouped)
            lightEff:setPosition(ccp(sx,totalHeight+45))
            lightEff:setScale(1)
            timerSpriteLv:addChild(lightEff)

            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setPosition(sx,totalHeight+45)
            timerSpriteLv:addChild(lightSp)
            lightSp:setScale(0.5)

            local time = 0.1--0.07
            local rotate1=CCRotateTo:create(time, 30)
            local rotate2=CCRotateTo:create(time, -30)
            local rotate3=CCRotateTo:create(time, 20)
            local rotate4=CCRotateTo:create(time, -20)
            local rotate5=CCRotateTo:create(time, 0)
            local delay=CCDelayTime:create(1)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            boxSp:runAction(repeatForever)
        elseif flag==3 then
            local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("openYear_box_draw_bkg.png",CCRect(20, 20, 1, 1),function ()end)
            -- lbBg:setScaleX(150/lbBg:getContentSize().width)
            lbBg:setPosition(sx,totalHeight+45)
            timerSpriteLv:addChild(lbBg,4)
            lbBg:setScale(1.2)

            local gsize = G_getLS(20,16)
            local hasRewardLb=GetTTFLabel(getlocal("activity_hadReward"),gsize)
            hasRewardLb:setPosition(sx,totalHeight+45)
            timerSpriteLv:addChild(hasRewardLb,5)
        end
        
    end
end

function acNationalday2018Tab3:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,250)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acNationalday2018VoApi:getAcVo()
    local backSprie = LuaCCSprite:createWithSpriteFrameName("acNationalday2018_bkg5.png",function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 250))
    backSprie:setPosition(ccp(30, 0))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    cell:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height

    self:initTop(backSprie)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local rewardTip = self:getRankRewardStr()
        local tabStr={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_nationalday2018_tab3_info6"),"",getlocal("ac_nationalday2018_tab3_info5"),"",getlocal("ac_nationalday2018_tab3_info4"),"",getlocal("ac_nationalday2018_tab3_info3"),"",getlocal("ac_nationalday2018_tab3_info2",{vo.rLimit}),"",getlocal("ac_nationalday2018_tab3_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(20, bkgH - 35))
    backSprie:addChild(menuDesc,1)

    local nameLb=GetTTFLabel(vo.alliancename or getlocal("ac_anniversary2_text2_4"),25)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.5, bkgH-20))
    backSprie:addChild(nameLb)

    local acLabel = GetTTFLabel(getlocal("recRewardTime")..": ",G_getLS(20,18))
    acLabel:setAnchorPoint(ccp(1,1))
    acLabel:setPosition(ccp(G_VisibleSizeWidth*G_getLS(0.3,0.5), nameLb:getPositionY()-30))
    acLabel:setColor(G_ColorGreen)
    backSprie:addChild(acLabel)

    local acVo = acNationalday2018VoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.acEt-24*3600,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,20)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setColor(G_ColorGreen)
    messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()))
    backSprie:addChild(messageLabel)

    local zfLb=GetTTFLabel(getlocal("ac_nationalday2018_lb4",{vo.score}),G_getLS(22,16))
    zfLb:setAnchorPoint(ccp(0.5, 1))
    zfLb:setPosition(ccp(bkgW*0.5, bkgH-80))
    backSprie:addChild(zfLb)

    local rankStr=vo.currank or getlocal("dimensionalWar_out_of_rank")
    local rankLb=GetTTFLabelWrap(getlocal("ac_Hfdz_task_tab2_lb8",{rankStr}),G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rankLb:setAnchorPoint(ccp(0, 1))
    rankLb:setPosition(ccp(35, zfLb:getPositionY()))
    backSprie:addChild(rankLb)

    if acNationalday2018VoApi:canPlay()==false and vo.currank and vo.currank<=vo.rNumLimit then
        local function touchReward()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
                    acNationalday2018VoApi:update(sData.data.nationalday2018)
                    FormatItem2(sData.data.nationalday2018.reward,true,true)
                    self:refresh()
                    self:daDian(4)
                end
            end
            socketHelper:nationalday2018_rankingReward(vo.currank,realSwitchSubTab)
        end
        local rewardSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png",touchReward)
        rewardSp:setTouchPriority(-(self.layerNum-1)*20-7)
        rewardSp:setPosition(bkgW-20,bkgH-20)
        rewardSp:setAnchorPoint(ccp(1,1))
        backSprie:addChild(rewardSp)
        rewardSp:setScale(0.5)
    end

    -- if acNationalday2018VoApi:canPlay()==false and vo.currank and vo.currank<vo.rNumLimit then
    --     local function touchReward()
    --         local function realSwitchSubTab(fn,data)
    --             local ret,sData=base:checkServerData(data)
    --             if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
    --                 acNationalday2018VoApi:update(sData.data.nationalday2018)
    --                 FormatItem2(sData.data.nationalday2018.reward,true,true)
    --                 self:refresh()
    --                 self:daDian(4)
    --             end
    --         end
    --         socketHelper:nationalday2018_rankingReward(vo.currank,realSwitchSubTab)
    --     end
    --     local rBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",touchReward)
    --     local rMenu=CCMenu:createWithItem(rBtn)
    --     rMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    --     rMenu:setPosition(bkgW-20,bkgH-20)
    --     rMenu:setAnchorPoint(ccp(1,1))
    --     rMenu:setScale(0.5)
    --     backSprie:addChild(rMenu)

    --     if vo.rw==1 or vo.rt>=vo.rGetLimit then
    --         rBtn:setEnabled(false)
    --     end
    -- end
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acNationalday2018Tab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,80)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local appear = acNationalday2018VoApi:getAppear()
    local cH=80
    local backSprie
    if appear > 1 then
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_rank_list_bg.png", CCRect(12, 12, 96, 96),function () end)
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    end
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH-5))
    backSprie:setPosition(ccp(30,cH-5))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cmSize=G_getLS(25,20)
    local vo=acNationalday2018VoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    local bkgW=backSprie:getContentSize().width
    local centerY = backSprie:getContentSize().height*0.5
    if (idx+1)<=3 then
        if appear > 1 then
            local rankBar
            if idx==0 then
                rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank1.png")
            elseif idx==1 then
                rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank2.png")
            elseif idx==2 then
                rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank3.png")
            end
            if rankBar then
                rankBar:setAnchorPoint(ccp(0,0.5))
                rankBar:setScaleY(backSprie:getContentSize().height/rankBar:getContentSize().height)
                rankBar:setPosition(ccp(0,centerY))
                backSprie:addChild(rankBar)
            end
        end
        local titleBkg2 = CCSprite:createWithSpriteFrameName("top"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 0.5))
        titleBkg2:setPosition(ccp(0, centerY))
        backSprie:addChild(titleBkg2)
    else
        local rankLb=GetTTFLabel(idx+1,cmSize)
        rankLb:setAnchorPoint(ccp(0.5, 0.5))
        rankLb:setPosition(ccp(30, centerY))
        backSprie:addChild(rankLb)
    end

    local nameLb=GetTTFLabel(cfg[4]..getlocal("ac_zjdz_lab5",{cfg[1]}),cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 0.5))
    nameLb:setPosition(ccp(bkgW*0.3, centerY))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_nationalday2018_lb4",{cfg[3]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 0.5))
    jifenLb:setPosition(ccp(bkgW*0.7, centerY))
    backSprie:addChild(jifenLb)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acNationalday2018Tab3:getRankRewardStr()
    local vo=acNationalday2018VoApi:getAcVo()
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
        local award = FormatItem(vo.giftList[k].r)
        for k1,v1 in pairs(award) do
            local nameStr=v1.name
            if k1==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v1.num
            else
                awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
            end
        end
        
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n\n"
    end
    rewardStr=rewardStr.."\n\n"
    return rewardStr
end

function acNationalday2018Tab3:getRankRd(rankNum)
    local vo=acNationalday2018VoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.giftList[k].r or {}
            end
        end
    end
    return {}
end

function acNationalday2018Tab3:refresh()
    local vo=acNationalday2018VoApi:getAcVo()

    if self.tv then
      self.cellLen=SizeOfTable(vo.rankingList or {})
      self.tv:reloadData()
      self.tv2:reloadData()
    end

end

function acNationalday2018Tab3:daDian(type)
 --    u    军团奖励领取人数（ac_nationalday2018_4）
 --    u    进度任务完成次数（ac_nationalday2018_5）
    local events={}
    events["ac_nationalday2018_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

function acNationalday2018Tab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
