acPersonalCheckPointTab1={
   rewardBtnState = nil,
}

function acPersonalCheckPointTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
   
    self.layerNum=nil

    self.des = nil -- 活动说明信息
    self.desH = nil -- 活动说明信息的高度
    self.rewardMenu = nil
    return nc;

end

function acPersonalCheckPointTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self.des = {}
    self.desH = {}
    self:initTableView()
    
    self:updateRewardBtn()

    return self.bgLayer
end

function acPersonalCheckPointTab1:getDes(content, size)
  local showMsg=content or ""
  local width=G_VisibleSizeWidth - 100
  local messageLabel=GetTTFLabelWrap(showMsg,size,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
  local height=messageLabel:getContentSize().height+20
  messageLabel:setDimensions(CCSizeMake(width, height+50))
  messageLabel:setColor(G_ColorYellowPro)
  return tonumber(height), messageLabel
end

-- 更新领奖按钮显示
function acPersonalCheckPointTab1:updateRewardBtn()

  local state = 1
  if acPersonalCheckPointVoApi:hadReward() == true then
      state = 3
  elseif acPersonalCheckPointVoApi:canReward() == true then
      state = 2
  else
      state = 1
  end
  if self.rewardBtnState ~= state then
      if self.rewardMenu ~= nil then
        self.bgLayer:removeChild(self.rewardMenu,true)
        self.rewardMenu = nil
      end
      self.rewardBtnState = state
      local function hadReward(tag,object)
      end

      local function getReward(tag,object)
        if G_checkClickEnable()==false then
          do
            return
          end
        end
        --领取奖励
        self:getReward()
      end

      local rewardBtn
      if state == 3 then
          rewardBtn =GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",hadReward,3,getlocal("activity_hadReward"),28)
          rewardBtn:setEnabled(false)
      else
        rewardBtn =GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",getReward,3,getlocal("newGiftsReward"),28)
        if state == 2 then
          rewardBtn:setEnabled(true)
        elseif state == 1 then
          rewardBtn:setEnabled(false)
        end
      end
      rewardBtn:setAnchorPoint(ccp(0.5, 0))
      self.rewardMenu=CCMenu:createWithItem(rewardBtn)
      self.rewardMenu:setPosition(ccp(G_VisibleSizeWidth/2,40))
      self.rewardMenu:setTouchPriority(-(self.layerNum-1)*20-8)
      self.bgLayer:addChild(self.rewardMenu) 
  end

end

function acPersonalCheckPointTab1:initTableView()
  local sy=G_VisibleSize.height-520
  local addAward=acPersonalCheckPointVoApi:getAcCfg2()
  if addAward then
      self:showAddAward(sy,250,addAward[1].award,addAward[1].star)
      sy=sy-250
  end

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  local height=0;
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,sy),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setPosition(ccp(0,140))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)

end

function acPersonalCheckPointTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 50,120 * SizeOfTable(acPersonalCheckPointVoApi:getAcCfg()))
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local bgH
    local acCfg = acPersonalCheckPointVoApi:getAcCfg()
    local rewardLen = SizeOfTable(acCfg)
    local singleH = 120
    bgH = singleH * rewardLen
    local titleH = 40

    local cfg
    local rank
    local award
    local h = 0
    for i=1,rewardLen do
        h = singleH * (rewardLen - i)

        local backSprie = G_addSp(cell, ccp(13,h + singleH*0.5), "acPersonnalCzheckPoint_cellBkg"..(i<3 and i or 4)..".png", {anchorCcp=ccp(0,0.5)})
        G_addSp(cell, ccp(60,h + singleH*0.5), "acPersonnalCzheckPoint_icon"..(i<4 and i or 4)..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})

        cfg = acCfg[i]
        rank = cfg.rank
        award = cfg.award
        if SizeOfTable(rank) > 1 then
          local rankTwoLable = GetTTFLabel(rank[1].."-"..rank[2], 26)
          rankTwoLable:setAnchorPoint(ccp(0.5,0.5))
          rankTwoLable:setPosition(ccp(60, h + singleH*0.5))
          cell:addChild(rankTwoLable,5)
        else
          if i > 3 then
            local rankOneLable = GetTTFLabel(rank[1], 26)
            rankOneLable:setAnchorPoint(ccp(0.5,0.5))
            rankOneLable:setPosition(ccp(60, h + singleH*0.5))
            cell:addChild(rankOneLable,5)
          end
        end

        self:addRewardIcons(FormatItem(award,true),cell, 120,h + singleH*0.5)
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

function acPersonalCheckPointTab1:addRewardIcons(award,bg,initX,initY)
  local function showInfoHandler(hd,fn,idx)
    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
      local item=award[idx]
      if item and item.name and item.pic and item.num and item.desc then
        propInfoDialog:create(sceneGame,item,self.layerNum+1)
      end
    end
  end
  
  if award ~= nil then
     for k,v in pairs(award) do
      local icon
      local pic=v.pic
      local iconScaleX=1
      local iconScaleY=1
      G_addItem(bg, self.layerNum, ccp(initX +(k-1)*85 ,initY), 80, v, {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
      --[[
      icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
      if icon:getContentSize().width>100 then
        iconScaleX=0.8*100/150
        iconScaleY=0.8*100/150
      else
        iconScaleX=0.8
        iconScaleY=0.8
      end
      icon:setScaleX(iconScaleX)
      icon:setScaleY(iconScaleY)
      icon:ignoreAnchorPointForPosition(false)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(ccp(initX +(k-1)*85 ,initY))
      icon:setIsSallow(false)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      bg:addChild(icon,1)
      icon:setTag(k)
      
      local numLabel=GetTTFLabel("x"..v.num,25)
      numLabel:setAnchorPoint(ccp(1,0))
      numLabel:setPosition(icon:getContentSize().width-10,0)
      icon:addChild(numLabel,1)
      numLabel:setScaleX(1/iconScaleX)
      numLabel:setScaleY(1/iconScaleY)

      -- if tostring(v.name)~=getlocal("honor") then
        
      -- end]]
    end
  end
end


function acPersonalCheckPointTab1:getReward()
  local function getRewardSuccess(fn,data)
    self:getRewardSuccess(fn,data)
  end
  PlayEffect(audioCfg.mouseClick)
  if acPersonalCheckPointVoApi:canReward() == true then
      socketHelper:getPersonalCheckPointReward(acPersonalCheckPointVoApi:getSelfRank(),getRewardSuccess)
  end
end

function acPersonalCheckPointTab1:getRewardSuccess(fn,data)
  local ret,sData=base:checkServerData(data)
  if ret==true then        
    local reward = acPersonalCheckPointVoApi:getMyReward()
    local awardTab=FormatItem(reward,true)
    for k,v in pairs(awardTab) do
      G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
    end
    G_showRewardTip(awardTab, true)

    acPersonalCheckPointVoApi:afterGetReward()
    self:updateRewardBtn() -- 更新领奖按钮
  elseif sData.ret==-1975 then
    acPersonalCheckPointVoApi:update()
  end
end

--添加新配置奖励展示
function acPersonalCheckPointTab1:showAddAward(sy,bkgH,rdTb,maxNum)
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("acRedbagback_bkg.png",CCRect(55,61,1,1),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,bkgH-20))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(25, sy-90))
    self.bgLayer:addChild(tvBg)

    local listBg=CCSprite:createWithSpriteFrameName("acFightRank_header.png")
    listBg:setAnchorPoint(ccp(0.5,0.5))
    tvBg:addChild(listBg)
    listBg:setPosition(ccp(tvBg:getContentSize().width*0.5,tvBg:getContentSize().height-20+10))

    local desLabel = GetTTFLabel(getlocal("ac_jjhd_award"),G_t15)
    desLabel:setAnchorPoint(ccp(0.5,0.5))
    desLabel:setPosition(ccp(tvBg:getContentSize().width*0.5,tvBg:getContentSize().height-5))
    tvBg:addChild(desLabel)

    local rdDataTb=FormatItem(rdTb,true,true)
    local sx=tvBg:getContentSize().width*0.5-(#rdDataTb-1)*120*0.5
    for k,v in pairs(rdDataTb) do
        local icon,iconScale = G_getItemIcon(v,80, true, self.layerNum,nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(sx+120*(k-1),tvBg:getContentSize().height-100))
        tvBg:addChild(icon,2)
    end

    local vo=acPersonalCheckPointVoApi:getAcVo()
    local maxPro=maxNum
    local curPro=checkPointVoApi:getStarNum() or 0
    local percentStr=curPro.."/"..maxPro
    local per=(curPro/maxPro)*100

    AddProgramTimer(tvBg,ccp(220,45),11,12,percentStr,"ac_germancard_pro2.png","ac_germancard_pro1.png",13,1,1)
    local timerSpriteLv=tolua.cast(tvBg:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local loadingBarBg = tolua.cast(tvBg:getChildByTag(13),"CCSprite")
    timerSpriteLv:setScaleX(0.9)
    progressLb:setScaleX(1.1)
    loadingBarBg:setScaleX(0.9)

    local function clkHandler(fn,data)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.personalCheckPoint then
              local acVo=acPersonalCheckPointVoApi:getAcVo()
              acVo:updateSpecialData(sData.data.personalCheckPoint) 
              self.btnItem1:setEnabled(false)
              if sData.data.personalCheckPoint.reward then
                FormatItem2(sData.data.personalCheckPoint.reward,true,true)
              end
              self:daDian(1)
            end
        end
        socketHelper:active_personalcheckbasereward(realSwitchSubTab)
    end
    local btnItem1=GetButtonItem("allianceshare_green.png","allianceshare_green2.png","allianceshare_green2.png",clkHandler,1,getlocal("ac_anniversary2_btn_get"),20)
    btnItem1:setAnchorPoint(ccp(1,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-3);
    btn1:setPosition(ccp(tvBg:getContentSize().width-30,20))
    tvBg:addChild(btn1)

    local function clkHandler(fn,data)
        G_goToDialog("cn",self.layerNum+1,true)
    end
    local goBtn=GetButtonItem("allianceshare_green.png","allianceshare_green2.png","allianceshare_green2.png",clkHandler,1,getlocal("ac_lighttower_tab1_btn2"),20)
    goBtn:setAnchorPoint(ccp(1,0))
    local goMenu=CCMenu:createWithItem(goBtn);
    goMenu:setTouchPriority(-(self.layerNum-1)*20-3);
    goMenu:setPosition(ccp(tvBg:getContentSize().width-30,20))
    tvBg:addChild(goMenu)
    if vo.re==1 then
      btnItem1:setEnabled(false)
    else
      btnItem1:setEnabled(true)
    end
    if curPro>=maxPro then
        goBtn:setVisible(false)
        btnItem1:setVisible(true)
    else
        goBtn:setVisible(true)
        btnItem1:setVisible(false)
    end

end
function acPersonalCheckPointTab1:daDian(type)
    -- 达成星级领奖的次数（ac_guanqiazhengba_1）
    local events={}
    if type==1 then
        events={ac_guanqiazhengba_1={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end
function acPersonalCheckPointTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self.rewardMenu =nil
    self.des = nil
    self.desH = nil -- 活动说明信息的高度
    self.tv=nil
    self.rewardBtnState = nil
    self = nil
end
