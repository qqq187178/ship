acJewelfactoryTab2 ={}
function acJewelfactoryTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acJewelfactoryTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJewelfactoryTab2:initTableView()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("ac_wsjkh_time_lb3"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acJewelfactoryVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-86400,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_jewelfactory_tab2_desc",{vo.rLimit}),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local infoSize=25
        if G_isLongLanguage() then
            infoSize=20
        end
        local td=smallDialog:new()
        local tabStr = nil 
        local rewardTip = self:getRankRewardStr(v)
        print(rewardTip)
        tabStr ={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_jewelfactory_tab2_info3"),getlocal("ac_jewelfactory_tab2_info2"),getlocal("ac_jewelfactory_tab2_info1",{vo.rLimit}),"\n",getlocal("shuoming")}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-190-220-90),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,110))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    local my = G_VisibleSize.height-190-150-15
    local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    smallBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,60))
    smallBkg:setAnchorPoint(ccp(0.5,0))
    smallBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,my-20))
    self.bgLayer:addChild(smallBkg)

    local playName=playerVoApi:getPlayerName()
    local lb_name=GetTTFLabel(playName,20)
    lb_name:setAnchorPoint(ccp(0.5, 0))
    lb_name:setPosition(ccp(G_VisibleSizeWidth*0.2, my))
    self.bgLayer:addChild(lb_name)

    local lb_num=GetTTFLabel(getlocal("ac_Jewelfactory_lab1",{vo.myNum}),20)
    lb_num:setAnchorPoint(ccp(0.5, 0))
    lb_num:setPosition(ccp(G_VisibleSizeWidth*0.5, my))
    self.bgLayer:addChild(lb_num)
    self.myNumLb=lb_num

    local myRank=self:getCurRank()
    local rankStr= (myRank and myRank>0) and myRank or getlocal("dimensionalWar_out_of_rank")
    local lb_rank=GetTTFLabel(getlocal("ac_Hfdz_task_tab2_lb8",{rankStr}),20)
    lb_rank:setAnchorPoint(ccp(0.5, 0))
    lb_rank:setPosition(ccp(G_VisibleSizeWidth*0.8, my))
    self.bgLayer:addChild(lb_rank)
    self.myRankLb=lb_rank

    local function rewardHandler( )
        local function getRankCallBack( fn,data )
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                acJewelfactoryVoApi:updateData(sData.data.jewelfactory) 
                FormatItem2(sData.data.jewelfactory.reward,true,true)
                self:updateUI()
            end
        end
        local vo=acJewelfactoryVoApi:getAcVo()
        local myRank=self:getCurRank()
        -- local rankNum=self:getAwardIdxByRank(myRank)
        socketHelper:jewelfactory_rankreward(myRank,getRankCallBack)--rank 排名
    end 

    self.rewardBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,nil,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu,2)
    self.rewardBtn:setEnabled(false)

    self:updateUI()
end

function acJewelfactoryTab2:getAwardIdxByRank(myRank)
    local vo=acJewelfactoryVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        if myRank>=v[1] and myRank<=v[2] then
            return k
        end
    end
    return 0
end

function acJewelfactoryTab2:getCurRank()
    local vo=acJewelfactoryVoApi:getAcVo()
    for k,v in pairs(vo.ranklist) do
        if playerVoApi:getUid()==v[1] then
            return k
        end
    end
    return -1
end

function acJewelfactoryTab2:getRankRewardStr(reawrdCfg)
    local vo=acJewelfactoryVoApi:getAcVo()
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
        local award = FormatItem(vo.rankReward[k])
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

function acJewelfactoryTab2:eventHandler(handler,fn,idx,cel)
    local vo=acJewelfactoryVoApi:getAcVo()
    local cellW = G_VisibleSizeWidth-40
    local cellH = 100
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(vo.ranklist or {})
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW,cellH)-- -100
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgW=self.bgLayer:getContentSize().width
        local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
        smallBkg:setContentSize(CCSizeMake(bkgW-60,cellH-5))
        smallBkg:setAnchorPoint(ccp(0.5,0))
        smallBkg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,5))
        cell:addChild(smallBkg)

        local fsize=20
        local info=vo.ranklist[idx+1]
        local my=cellH*0.5
        if G_isLongLanguage() then
            fsize=16
        end

        local lb_rank=GetTTFLabel(idx+1,fsize)
        lb_rank:setAnchorPoint(ccp(0, 1))
        lb_rank:setPosition(ccp(20, cellH-15))
        smallBkg:addChild(lb_rank)

        local lb_name=GetTTFLabel(info[2],fsize)
        lb_name:setAnchorPoint(ccp(0, 1))
        lb_name:setPosition(ccp(50, cellH-15))
        smallBkg:addChild(lb_name)

        local lb_jifen=GetTTFLabel(getlocal("ac_Jewelfactory_lab1",{info[3]}),fsize)
        lb_jifen:setAnchorPoint(ccp(0, 0))
        lb_jifen:setPosition(ccp(20, 15))
        smallBkg:addChild(lb_jifen)

        local awardIdx=self:getAwardIdxByRank(idx+1)
        local awardTb=FormatItem(vo.rankReward[awardIdx])
        -- 检查tableview是否滑动
        local function checkIsScrolled()
            if self.tv and self.tv:getIsScrolled()==true then
                return false
            end
        end
        for k,v in pairs(awardTb) do
            local iconSp = G_getItemIcon(v,60,true,self.layerNum,checkIsScrolled,nil,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setPosition(ccp(200+k*90,cellH*0.5))
            cell:addChild(iconSp)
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

function acJewelfactoryTab2:updateUI()
    local acVo = acJewelfactoryVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        else
            if self.tv then
              -- local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              -- self.tv:recoverToRecordPoint(recordPoint)
            end

            local isStop=acJewelfactoryVoApi:acIsStop()
            local curRank=self:getCurRank()
            local canDraw=curRank<=acVo.section[#acVo.section][2] and curRank>0
            if isStop==true and acVo.isDraw==false and canDraw==true then
                self.rewardBtn:setEnabled(true)
            else
                self.rewardBtn:setEnabled(false)
            end

            if self.myNumLb then
                self.myNumLb:setString(getlocal("ac_Jewelfactory_lab1",{acVo.myNum}))
                local myRank=self:getCurRank()
                local rankStr= (myRank and myRank>0) and myRank or getlocal("dimensionalWar_out_of_rank")
                self.myRankLb:setString(getlocal("ac_Hfdz_task_tab2_lb8",{rankStr}))
            end
        end
    end
end

function acJewelfactoryTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end