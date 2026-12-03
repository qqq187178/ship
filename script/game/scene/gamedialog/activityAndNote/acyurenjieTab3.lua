acyurenjieTab3 ={}
function acyurenjieTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acyurenjieTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acyurenjieVoApi:getAcVo()
    self.cfg=foolday2018Cfg["cfg"..vo.cfg]
    self:initTableView()
    return self.bgLayer
end

function acyurenjieTab3:updateUI()
    local acVo = acyurenjieVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.tv then
              self.cellLen=SizeOfTable(acVo.rankingList)
              -- local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              -- self.tv:recoverToRecordPoint(recordPoint)
            end

            local vo=acyurenjieVoApi:getAcVo()
            if self.curJFLb then
                if vo.currank==999 then
                    self.curJFLb:setString(getlocal("ac_Hfdz_task_tab2_lb1",{vo.jifen,getlocal("dimensionalWar_out_of_rank")}))
                else
                    self.curJFLb:setString(getlocal("ac_Hfdz_task_tab2_lb1",{vo.jifen,vo.currank}))
                end

                self.btn1:setEnabled(true)
                local tipStr=getlocal("ac_yurenjie_lab16",{acVo.r,self.cfg.rGetLimit})
                self.statLb:setColor(G_ColorRed)
                if playerVoApi:getPlayerAid()==0 then
                    tipStr=getlocal("ac_allianceshare_lab5")
                    self.btn1:setEnabled(false)
                elseif acyurenjieVoApi:acIsDrawTime()==false then
                    tipStr=getlocal("ac_Hfdz_task_tab2_lb7")
                    self.btn1:setEnabled(false)
                elseif vo.jifen<self.cfg.rLimit or vo.currank==999 then
                    tipStr=getlocal("dimensionalWar_out_of_rank")
                    self.btn1:setEnabled(false)
                elseif vo.draw_r6==true then
                    tipStr=getlocal("ac_anniversary2_btn_got")
                    self.btn1:setEnabled(false)
                elseif acVo.r>=self.cfg.rGetLimit then
                    -- tipStr=getlocal("ac_anniversary2_btn_got")
                    self.btn1:setEnabled(false)
                else
                    self.statLb:setColor(G_ColorWhite)
                end
                self.statLb:setString(tipStr)
            end
        end
    end
end

function acyurenjieTab3:dispose()
    self.cfg=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acyurenjieTab3:initTableView()
    self:initTitle()

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg3.png")
    titleBkg2:setAnchorPoint(ccp(0.5,0.5))
    titleBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(titleBkg2)

    local cmSize=25
    if G_isLongLanguage()==true then
        cmSize=20
    end
    local vo=acyurenjieVoApi:getAcVo()

    local lb1=GetTTFLabelWrap(getlocal("ac_Hfdz_task_tab2_lb3",{self.cfg.rLimit}),cmSize,CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setAnchorPoint(ccp(0.5, 0.5))
    lb1:setColor(ccc3(254,246,206))
    lb1:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-355))
    self.bgLayer:addChild(lb1)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    backSprie:setPosition(ccp(30,lb1:getPositionY()-30))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(backSprie)

    local curJFLb=GetTTFLabelWrap("",cmSize,CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(0.5, 1))
    curJFLb:setColor(ccc3(254,246,206))
    curJFLb:setPosition(ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height-10))
    backSprie:addChild(curJFLb)
    self.curJFLb=curJFLb

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.foolday2018 then
                acyurenjieVoApi:updata(sData.data.foolday2018)
                local rdTb=self:getRankRd(vo.currank)
                FormatItem2(rdTb,true,true)
                self:updateUI()
            end
        end
        socketHelper:foolday2018_rankingReward(vo.currank,realSwitchSubTab)
    end

    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,1,getlocal("ac_anniversary2_btn_get"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width*0.5,10))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(buyBtn)
    self.btn1=buyItem

    local statLb=GetTTFLabel("",20)
    statLb:setAnchorPoint(ccp(0.5,0))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(backSprie:getContentSize().width*0.5,80)
    backSprie:addChild(statLb)
    self.statLb=statLb

    --排行榜标题
    local sy=backSprie:getPositionY()-backSprie:getContentSize().height-150
    local titleBkg3 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg3:setAnchorPoint(ccp(0.5, 0.5))
    titleBkg3:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(titleBkg3)

    local rank_desc_lb = GetTTFLabel(getlocal("mainRank"),24)
    rank_desc_lb:setAnchorPoint(ccp(0.5,0.5))
    rank_desc_lb:setPosition(ccp(G_VisibleSizeWidth*0.5, 100+sy+25))
    self.bgLayer:addChild(rank_desc_lb,3)

    self.cellLen=SizeOfTable(vo.rankingList)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy+65),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    self:updateUI()
end

function acyurenjieTab3:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, 160))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("ac_wsjkh_time_lb3"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acyurenjieVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_yurenjie_tab3_desc"),25,kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local infoSize=G_getLS(25,20)
        local td=smallDialog:new()
        local rewardTip = self:getRankRewardStr()
        local tabStr ={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_yurenjie_tab3_info3"),getlocal("ac_yurenjie_tab3_info2",{self.cfg.aTaskLimit}),getlocal("ac_yurenjie_tab3_info1"),"\n",getlocal("shuoming")}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acyurenjieTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,160)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    backSprie:setPosition(ccp(30,5))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cmSize=25
    if G_isLongLanguage()==true then
        cmSize=20
    end
    
    local vo=acyurenjieVoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    local bkgW=backSprie:getContentSize().width

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_rank_"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 1))
        titleBkg2:setPosition(ccp(0, backSprie:getContentSize().height-2))
        backSprie:addChild(titleBkg2)
    end

    local rankLb=GetTTFLabel(idx+1,cmSize)
    rankLb:setAnchorPoint(ccp(0.5, 1))
    rankLb:setPosition(ccp(30, cH-10))
    backSprie:addChild(rankLb)

    local nameLb=GetTTFLabel(cfg[4]..getlocal("ac_yurenjie_lab14",{cfg[1]}),cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.3, rankLb:getPositionY()+5))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_Hfdz_task_tab2_lb5",{cfg[3]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 1))
    jifenLb:setPosition(ccp(bkgW*0.7, rankLb:getPositionY()))
    backSprie:addChild(jifenLb)

    -- local rdLb=GetTTFLabelW(getlocal("ac_Hfdz_task_tab2_lb6"),cmSize)
    -- rdLb:setAnchorPoint(ccp(0, 0.5))
    -- rdLb:setPosition(ccp(10, 70))
    -- backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=self:getRankRd(idx+1)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,15)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,0)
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

function acyurenjieTab3:getRankRewardStr()
    local rewardStr = ""
    for k,v in pairs(self.cfg.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(self.cfg.rank[k])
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

function acyurenjieTab3:getRankRd(rankNum)
    local vo=acyurenjieVoApi:getAcVo()
    for k,v in pairs(self.cfg.section) do
        if rankNum>=v[1] and rankNum<=v[2] then
            return self.cfg.rank[k] or {}
        end
    end
    return {}
end

