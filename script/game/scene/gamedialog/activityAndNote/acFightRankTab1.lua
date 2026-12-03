
acFightRankTab1={
   rewardBtnState = nil,
}

function acFightRankTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.des = nil -- 活动说明信息
    self.desH = 120 -- 活动说明信息的高度
    self.rewardMenu = nil

    return nc;

end

function acFightRankTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    self:initTableView()
    
    self:updateRewardBtn()


    return self.bgLayer
end

-- 更新领奖按钮显示
function acFightRankTab1:updateRewardBtn()
  --print("刷新领奖按钮~~~~~~~~~~~~",acFightRankVoApi:hadReward(),acFightRankVoApi:canReward(),self.rewardBtnState, state)
  local state = 1
  if acFightRankVoApi:hadReward() == true then
      state = 3
  elseif acFightRankVoApi:canReward() == true then
      state = 2
  else
      state = 1
  end
  if self.rewardBtnState ~= state and self.bgLayer ~= nil then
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
          rewardBtn =GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",hadReward,3,getlocal("activity_hadReward"),G_getLS(25,20))
          rewardBtn:setEnabled(false)
      else
        rewardBtn =GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",getReward,3,getlocal("newGiftsReward"),G_getLS(25,20))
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

function acFightRankTab1:initTableView()
  local acVo = acFightRankVoApi:getAcVo()
  if(acVo.cfg and acVo.cfg==2)then
     self.cfg = acFightRankVoApi:getCfg().rankList
     self.tvH=#self.cfg*120+120+270
  else
     self.cfg = acFightRankVoApi:getCfg().rankList
     self.tvH=#self.cfg*120+120
  end

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  local height=0;
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_VisibleSize.height-520),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setPosition(ccp(0,140))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)

end


function acFightRankTab1:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_zhanlidabipin_1"
        events={ac_zhanlidabipin_1={type=1,value=1}}--领取战力20K奖励的次数
    elseif type==2 then
        oneKey="ac_zhanlidabipin_2"
        events={ac_zhanlidabipin_2={type=1,value=1}}--领取战力30K奖励的次数
    elseif type==3 then
        oneKey="ac_zhanlidabipin_3"
        events={ac_zhanlidabipin_3={type=1,value=1}}--领取战力50K奖励的次数
    else
        do return end
    end
    G_dadian(events)
end


function acFightRankTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_SW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tvH=self.tvH
    local acVo = acFightRankVoApi:getAcVo()
    if(acVo.cfg and acVo.cfg==2)then
         local function cellClick(hd,fn,index)
          end
          local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
          backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 70,252))
          backSprie:setAnchorPoint(ccp(0,1))
          backSprie:setPosition(ccp(10,tvH-15))
          cell:addChild(backSprie,1)
          tvH=tvH-270

          local listBg=CCSprite:createWithSpriteFrameName("acFightRank_header.png")
          listBg:setAnchorPoint(ccp(0.5,0.5))
          backSprie:addChild(listBg)
          listBg:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-20+10))

          local desLabel = GetTTFLabel(getlocal("activity_fightRank_sub_title"),G_t15)
          desLabel:setAnchorPoint(ccp(0.5,0.5))
          -- desLabel:setColor(G_ColorYellowPro)
          desLabel:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-5))
          backSprie:addChild(desLabel)

          local cfg = acFightRankVoApi:getCfg().allCanGet
          local acVo=acFightRankVoApi:getAcVo()
          local function checkTvScroll()
              if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  return true
              else
                  return false
              end
          end
          for i=1,3 do
              local award=FormatItem(cfg[i].award,nil,true)[1]
              local icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll,_,_,_,_,_,_,_,true)
              icon:setTouchPriority(-(self.layerNum-1)*20-2)
              icon:setAnchorPoint(ccp(0.5,0.5))
              icon:setPosition(ccp(130+(i-1)*160,backSprie:getContentSize().height-90))
              backSprie:addChild(icon)

              local numLabel=GetTTFLabel("x"..FormatNumber(award.num),20/iconScale)
              numLabel:setAnchorPoint(ccp(1,0))
              numLabel:setPosition(icon:getContentSize().width-10,5)
              icon:addChild(numLabel,1)

              local fightNum = GetTTFLabel(getlocal("activity_fightRank_fight_num",{FormatNumber(cfg[i].fight)}),20)
              fightNum:setAnchorPoint(ccp(0.5,0.5))
              fightNum:setPosition(ccp(130+(i-1)*160,backSprie:getContentSize().height-160))
              backSprie:addChild(fightNum)

              local function goBtnCallback()
                  PlayEffect(audioCfg.mouseClick)
                  local function getRewardCallback(fn,data)
                      local ret,sData=base:checkServerData(data)
                      print_r(sData,"getRewardCallback")
                      if ret==true then
                          if self.bgLayer and tolua.cast(self.bgLayer, "CCLayer") ~= nil then
                              acVo:updateSpecialData(sData.data.fightRank)
                              self:daDian(i)

                              local reward=FormatItem(sData.data.fightRank.reward,true)
                              for k,v in pairs(reward) do
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                              end
                              G_showRewardTip(reward, true)

                              local recordPoint = self.tv:getRecordPoint()
                              self.tv:reloadData()
                              self.tv:recoverToRecordPoint(recordPoint)
                          end
                      end
                  end
                  socketHelper:active_fightrankbasereward(i,getRewardCallback)
              end
              local btnStr = getlocal("ac_anniversary2_btn_get")
              if(acVo.rewardlog and acVo.rewardlog[i]==1)then
                btnStr = getlocal("ac_anniversary2_btn_got")
              else
              end
              local goBtn=GetButtonItem("ac_common_btn14.png","ac_common_btn15.png","ac_common_btn15.png",goBtnCallback,6,btnStr,22,7)
              goBtn:setAnchorPoint(ccp(0.5,0.5))
              local goMenu=CCMenu:createWithItem(goBtn)
              goMenu:setTouchPriority(-(self.layerNum-1)*20-2)
              goMenu:setPosition(ccp(130+(i-1)*160,backSprie:getContentSize().height-210))
              backSprie:addChild(goMenu)

              if(acVo.rewardlog and acVo.rewardlog[i]==0 and playerVoApi:getPlayerPower()>=cfg[i].fight)then
                goBtn:setEnabled(true)
              else
                goBtn:setEnabled(false)
              end
          end
    end

    local fightBkg = G_addSp(cell, ccp(13,tvH-8), "acFightRank_bkg1.jpg", {anchorCcp=ccp(0,1)})
    G_addWrapLb(fightBkg, ccp(20, G_getH(fightBkg)*0.5), getlocal("activity_fightRank_typeDes"), G_getLS(20,16), 360, {anchorCcp=ccp(0,0.5)})
     
    local function gotoFun()
        G_closeAllCommonDialog()
        require "luascript/script/game/scene/gamedialog/playerDialog/powerGuideNewDialog"
        local dialog=powerGuideNewDialog:new(classIndex)
        local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("powerGuide_title"),true,3)
        sceneGame:addChild(layer,3)
    end
    G_addBtn(fightBkg, self.layerNum, ccp(430,G_getH(fightBkg)*0.5), getlocal("activity_heartOfIron_goto"), "ac_common_btn15.png","ac_common_btn16.png", gotoFun, {anchorCcp=ccp(0,0.5)})

    local bgH=tvH
    local acCfg = nil
    if(acVo.cfg and acVo.cfg==2)then
      acCfg = acFightRankVoApi:getCfg().rankList
    else
      acCfg = acFightRankVoApi:getCfg().rankList
    end
    local rewardLen = SizeOfTable(acCfg)
    local singleH = 120
    bgH = singleH * rewardLen
    local titleH = 40

    local cfg
    local rank
    local award
    local h = 0
    for i=1,rewardLen do
        h = singleH * (rewardLen - i)+10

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
        --G_addItem(cell, self.layerNum, ccp(120,h + singleH*0.5), G_getH(cell)-30, FormatItem(award,true), {anchorCcp=ccp(0,0), touchNum=2})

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

function acFightRankTab1:addRewardIcons(award,bg,initX,initY)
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

function acFightRankTab1:getReward()
  local function getRewardSuccess(fn,data)
    self:getRewardSuccess(fn,data)
  end
  PlayEffect(audioCfg.mouseClick)
  if acFightRankVoApi:canReward() == true then
      socketHelper:getFightReward(acFightRankVoApi.selfList[3], getRewardSuccess)
  end
end

function acFightRankTab1:getRewardSuccess(fn,data)
  local ret,sData=base:checkServerData(data)
  if ret==true then        
    local reward = acFightRankVoApi:getRewardByRank()
    local awardTab=FormatItem(reward,true)
    for k,v in pairs(awardTab) do
      G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
    end
    G_showRewardTip(awardTab, true)

    acFightRankVoApi:afterGetReward()
    self:updateRewardBtn() -- 更新领奖按钮
  end
end

function acFightRankTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self.rewardMenu =nil
    self.des = nil
    self.desH = nil -- 活动说明信息的高度
    selfrewardBtnState = nil
    self.tv=nil
    self = nil
end
