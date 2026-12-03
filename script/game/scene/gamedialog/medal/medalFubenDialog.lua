--指挥官勋章副本主面板
medalFubenDialog=commonDialog:new()

function medalFubenDialog:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    self.numLb = nil--挑战次数
    self.challengeLb = nil --挑战次数文字
    self.selectIndexTb = nil--每章选择的关卡
    self.lastSelectIndexTb = nil
    self.dialogShowTs = nil--面板显示时间
    self.listViewTb = nil
    require "luascript/script/game/scene/gamedialog/medal/medalListView"

    G_ap("public/acJjjg/acJjjgImages")

    return nc
end
function medalFubenDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index=index+1
    end
end

function medalFubenDialog:doUserHandler()
    self.panelLineBg:setOpacity(0)
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-95))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,20))


    local posY = self.bgLayer:getContentSize().height-160
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBg = CCSprite:create("public/medal/medalFuBenBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local descLb=GetTTFLabelWrap(getlocal("medal_fuben_desc",{medalVoApi:getNPCDecrease()}),G_getLS(20,18),CCSizeMake(titleBg:getContentSize().width-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(20,titleBg:getContentSize().height - 10))

    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(titleBg)

    titleBg:addChild(descLb)

    self.titleBg=titleBg

    local function onTouchInfo()
      if G_checkClickEnable()==false then
          do return end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local tipsSize=25
      if G_isLongLanguage()==true then
          tipsSize=20
      end
      -- 提示文字
      local infoTb = {" ",getlocal("medal_fuben_info6"),getlocal("medal_fuben_info5"),getlocal("medal_fuben_info4"),getlocal("medal_fuben_info3"),getlocal("medal_fuben_info2",{medalVoApi:getNPCDecrease()}),getlocal("medal_fuben_info1",{medalVoApi:getFuBenInitNum()})," "}
      local tabColor = {}

      local sd=smallDialog:new()
      local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,tipsSize,tabColor)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
      dialogLayer:setPosition(ccp(0,0))
    end

    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",onTouchInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(titleBg:getContentSize().width - 10,titleBg:getContentSize().height - 10))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    titleBg:addChild(infoBtn)

    -- 挑战次数底
    local cNumBg = G_addSp(titleBg, ccp(G_SW-40, 110), "medal_fuben_cNumBg.png", {anchorCcp=ccp(1, 0.5), childNum=1})
    local btnY = G_getH(cNumBg)/2
    local function addCallBack()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      local hasBuyNum = medalVoApi:getBuyNum()
      local canBuyNum = medalVoApi:getFuBenMaxBuyNum()
      if (canBuyNum-hasBuyNum)>0 then -- 可以购买
          local useGems = medalVoApi:getFuBenBuyNumCost()
          local function onConfirm()
              -- 判断钻石是否足够
              local needGem = useGems - playerVoApi:getGems()
              if needGem>0 then
                  GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,useGems)
              else
                  local function buyCallBack()
                    self:refreshNumLb()
                  end
                  medalVoApi:buyFuBenNum(buyCallBack)
              end
          end
          smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("medal_fuben_buyNum_prompt",{useGems,medalVoApi:getFuBenEachBuyNum(),hasBuyNum,canBuyNum}),nil,self.layerNum+1)
      else -- 无法购买
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_noCanBuy"),28)
      end
    end
    local addItem, addBtn = G_addBtn(cNumBg, self.layerNum, ccp(G_getW(cNumBg)+20,btnY), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", addCallBack, {anchorCcp=ccp(1,0.5), touchNum=4})

    -- 挑战次数
    local numLb=GetTTFLabel("",G_t11)
    numLb:setAnchorPoint(ccp(1,0.5))
    numLb:setPosition(ccp(addBtn:getPositionX() - addItem:getContentSize().width - 10,btnY))
    cNumBg:addChild(numLb)
    self.numLb=numLb

    local challengeLb = GetTTFLabel(getlocal("super_weapon_challenge_num"),G_t5)
    cNumBg:addChild(challengeLb)
    challengeLb:setAnchorPoint(ccp(1,0.5))
    challengeLb:setPosition(numLb:getPositionX() - numLb:getContentSize().width, btnY)
    self.challengeLb = challengeLb

    self:refreshNumLb()

    -- 进度宝箱优化
    self:addSchBar()
end

function medalFubenDialog:addSchBar()
    if self.barLayer then
        self.barLayer:removeFromParentAndCleanup(true)
        self.barLayer = nil
    end
    self.barLayer = CCLayer:create()
    self.barLayer:setAnchorPoint(ccp(0,0))
    self.barLayer:setPosition(0, 0)
    self.titleBg:addChild(self.barLayer, 1)

    -- 进度条底
    local barBg = G_addScale9Sp(self.barLayer, ccp(0, 0), "medal_fuben_barBkg.png", CCRect(13, 80, 2, 2), CCSizeMake(G_SW, 89), {anchorCcp=ccp(0,0), childNum=0} )

    local descBg = G_addSp(self.barLayer, ccp(0, 110), "ac_jjjg_barBkg.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    -- 当前宝箱进度（徽章副本战斗胜利多少次）
    local curSch = medalVoApi:getFubenBoxSch()
    G_addWrapLb(self.barLayer, ccp(20, 110), getlocal("ac_cszx_dqjd", {curSch}), G_getLS(20, 18), 360, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2}) -- ccc3(230,210,143)

    -- 宝箱进度条
    local percent = self:getPercentageValue()
    
    local barX,barY = G_SW/2, 37
    local barName1 = "medal_fuben_proBg.png"
    local barName2 = "medal_fuben_pro.png"
    AddProgramTimer(self.barLayer,ccp(barX,barY),11,12,nil,barName1,barName2,13,1.1,1)
    local proBar = tolua.cast(self.barLayer:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(percent)

    -- 宝箱节点
    self:addScheduleBox(self.barLayer, barY, proBar)
end

function medalFubenDialog:addScheduleBox(parent, boxY, bar)
    local bList = medalVoApi:getFubenBoxCfg()
    local curSch = medalVoApi:getFubenBoxSch()
    local awardTbSize = SizeOfTable(bList)

    local perW = G_getW(bar)*1.2/awardTbSize
    local function boxTouch(object, name, tag)
        local boxIndex = tag - 1000
        local rFlag = medalVoApi:getBoxRFlag(boxIndex)
        local bCfg = bList[boxIndex]

        local tipStr = ""
        if rFlag == 0 or rFlag == 2 then
            -- 奖励预览
            local function btnCallFunc()

            end
            G_showReward4(self.layerNum+1, CCSizeMake(540, 560), getlocal("confirm"), btnCallFunc,bCfg.r, getlocal("badge_fuben_boxTitle"..boxIndex), true)
            do return end
        end
        
        -- 领奖
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                if sData.data.badge then
                    medalVoApi:initData(sData.data.badge)
                end

                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                end
                
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:addSchBar()
                end

                -- 打点
                G_dadian2("medal_fubenBox_"..boxIndex, 1)
            end
        end
        socketHelper:siren_fubenBox(boxIndex,realSwitchSubTab)
    end
    for i = 1, awardTbSize, 1 do
        local needSchedule = bList[i].need -- 目标进度
        local boxX = i * perW
        local rFlag = medalVoApi:getBoxRFlag(i)

        -- 宝箱
        local boxPic = "medal_fuben_schBox"..i..".png" -- 不能领取的
        if rFlag == 2 then -- 领过的
            boxPic = "medal_fuben_schBoxOpen"..i..".png"
        end
        
        local boxSp = G_addSp(parent, ccp(boxX-45, boxY+10), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=5, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        -- boxSp:setScale(70/G_getW(boxSp))
        -- 光效
        -- local boxEffSp = G_addOneEff(parent, ccp(boxSp:getPositionX(), boxSp:getPositionY()-10), 9, "ac_lzjs_iconEff_v1_",{startIdx=0, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, tag=2000+i, scale=0.8})
        -- G_setBlendFunc(boxEffSp, GL_SRC_ALPHA, GL_ONE)

        local boxEffSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        boxEffSp:setAnchorPoint(ccp(0.5,0.5))
        boxEffSp:setPosition(ccp(boxSp:getPositionX(), boxSp:getPositionY()))
        parent:addChild(boxEffSp,4)
        -- 缩放
        local lightScale = (boxSp:getContentSize().width+20)/boxEffSp:getContentSize().width
        boxEffSp:setScale(lightScale)

        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        boxEffSp:runAction(acForever)

        local boxEffSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        boxEffSp1:setAnchorPoint(ccp(0.5,0.5))
        boxEffSp1:setPosition(ccp(boxEffSp:getPositionX(), boxEffSp:getPositionY()))
        parent:addChild(boxEffSp1, 4)
        boxEffSp1:setScale(lightScale)

        local acRotate1 = CCRotateBy:create(1,-90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        boxEffSp1:runAction(acForever1)

        boxEffSp:setVisible(rFlag == 1)
        boxEffSp1:setVisible(rFlag == 1)

        local numBg = G_addSp(parent, ccp(boxSp:getPositionX(), boxY-23), "medal_fuben_barNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=6})
        local scoreNumLb = G_addLb(numBg, getCenterPoint(numBg), needSchedule, 18, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
end

-- 当前进度百分比
function medalFubenDialog:getPercentageValue()
    local boxList = medalVoApi:getFubenBoxCfg()
    local curSch = medalVoApi:getFubenBoxSch()
    local len = SizeOfTable(boxList)
    local maxPoint = boxList[len].need

	local curPoint= math.min(curSch, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return boxList[i1].need
	end

	local function getPer()
		local pW=100/len
		local per=0
		for i=1,len,1 do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if curPoint>=curNum then
				per=per+pW
			else
				per=per+(curPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

--设置对话框里的tableView
function medalFubenDialog:initTableView()
    self.selectIndexTb = {}
    self.lastSelectIndexTb = {}
    self.listViewTb = {}

    local tvY = 25
    local tvHeight = self.bgLayer:getContentSize().height-G_getH(self.titleBg)-160-tvY
    local function callBack(...)
     return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(20,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self.dialogShowTs = G_getWeeTs(base.serverTime)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalFubenDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return medalVoApi:getFubenCfgNum(self.selectedTabIndex)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-40,184)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW = G_VisibleSizeWidth-40
        local cellH = 184
        local showH = cellH-5
        local chapterIndex = idx+1
        local chapterCfg = medalVoApi:getFubenCfgByIndex(chapterIndex,self.selectedTabIndex)

        local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png",CCRect(245, 70, 2, 2),function ( ... ) end)
        cellBg:setAnchorPoint(ccp(0.5,1))
        cellBg:setContentSize(CCSizeMake(cellW,showH))
        cellBg:setPosition(ccp(cellW/2,cellH))
        cell:addChild(cellBg)

        local function showRewardDialog(hd,fn,tag)
          if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              PlayEffect(audioCfg.mouseClick)
              local rewardIndex = math.floor(tag / 100)
              local selectIndex = 1
              if self.selectIndexTb[chapterIndex] then
                  selectIndex = self.selectIndexTb[chapterIndex]
              end
              medalVoApi:showFubenRewardSmallDialog(rewardIndex,selectIndex,self.selectedTabIndex,self.layerNum+1)
          end
        end
        local rewardIconBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),showRewardDialog)
        rewardIconBg:setAnchorPoint(ccp(0.5,0.5))
        rewardIconBg:setTouchPriority(-(self.layerNum-1)*20-2)
        rewardIconBg:setContentSize(CCSizeMake(140,showH-80))
        rewardIconBg:setPosition(ccp(70,showH/2))
        rewardIconBg:setIsSallow(true)
        rewardIconBg:setTag(100*chapterIndex)
        rewardIconBg:setOpacity(0)
        cellBg:addChild(rewardIconBg)
        local rewardIconTb = {}
        local rewardIconPos = {}
        local centerX,centerY = rewardIconBg:getContentSize().width/2, rewardIconBg:getContentSize().height/2
        local iconScale = 0.9
        if chapterIndex > 3 then
            rewardIconTb = {1,2,3,4,5,6}
            iconScale = 0.6
            rewardIconPos={ccp(centerX-40,centerY+25),ccp(centerX,centerY+25),ccp(centerX+40,centerY+25),
                           ccp(centerX-40,centerY-25),ccp(centerX,centerY-25),ccp(centerX+40,centerY-25)}
        else
            local startIndex = 1+(chapterIndex-1)*2
            rewardIconTb = {startIndex,startIndex+1}
            rewardIconPos={ccp(centerX-20,centerY-10),ccp(centerX+20,centerY+10)}
        end
        local len = SizeOfTable(rewardIconTb)
        for i=1,len do
          local iconSp = CCSprite:createWithSpriteFrameName("medal_icon_pos"..rewardIconTb[i].."_color6.png")
          iconSp:setAnchorPoint(ccp(0.5,0.5))
          iconSp:setScale(iconScale)
          iconSp:setPosition(rewardIconPos[i])
          rewardIconBg:addChild(iconSp)

          local addSp = CCSprite:createWithSpriteFrameName("medal_fuben_icon.png")
          addSp:setAnchorPoint(ccp(0.5,0.5))
          addSp:setPosition(getCenterPoint(iconSp))
          iconSp:addChild(addSp)
        end


        local openWeekStr
        local isActive
        if self.selectedTabIndex == 0 then
            openWeekStr = medalVoApi:getFuBenActiveStr(chapterIndex)
            isActive = medalVoApi:getFuBenIsActive(chapterIndex)
        else
            openWeekStr = getlocal("medal_fuben_openInActivity")
            local activityVo = activityVoApi:getActivityVo("siren")
            if activityVo and activityVoApi:isStart(activityVo) == true then
                isActive = true
            else
                isActive = false
            end
        end
        if openWeekStr then
          local openWeekLb = GetTTFLabel(openWeekStr,G_t5)
          openWeekLb:setAnchorPoint(ccp(0.5,0.5))
          openWeekLb:setPosition(cellW/2,showH/2 + 45)
          cellBg:addChild(openWeekLb)
        end

        local tipLb=GetTTFLabelWrap(getlocal("medal_fuben_new"),G_t4,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tipLb:setAnchorPoint(ccp(0,0.5))
        tipLb:setPosition(ccp(159,showH/2 - 45))
        cellBg:addChild(tipLb)
        tipLb:setVisible(false)

        
        local selectIndex=1
        if self.selectIndexTb[chapterIndex] then
            selectIndex = self.selectIndexTb[chapterIndex]
        else
            self.selectIndexTb[chapterIndex] = 1
        end
        local idTb = {}
        local passNum
        local openIndex = 0
        for i=1,SizeOfTable(chapterCfg) do
          if passNum and passNum == 0 then --上一关未通关
            idTb[i] = -1
          else
            if self.selectedTabIndex == 0 then
              passNum = medalVoApi:getFuBenPassNum(chapterIndex,i)
            else
              passNum = medalVoApi:getFuBenForAcPassNum(chapterIndex,i)
            end
            idTb[i] = passNum
            openIndex = i
          end
        end
        if selectIndex < openIndex then
          tipLb:setVisible(true)
        end

        local function callFun1(selectIdx)
            selectIndex=selectIdx
            self.selectIndexTb[chapterIndex] = selectIdx
            if selectIndex < openIndex then
              tipLb:setVisible(true)
            else
              tipLb:setVisible(false)
            end
        end
        local listView=medalListView:new()
        local listLayer=listView:create(callFun1,self.layerNum+1,selectIndex,idTb,-(self.layerNum-1)*20-2,(chapterIndex>1 and 1 or 2))
        cellBg:addChild(listLayer)
        listLayer:setPosition(150,showH/2 - 20)
        table.insert(self.listViewTb,listView)
        -- 进攻/扫荡
        local function fightHandler(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end
              PlayEffect(audioCfg.mouseClick)
              local fightIndex = math.floor(tag % 100)
              
              local function afterBattle()
                self:update()
              end

              local function nextHandler()
                  local dotype
                  if fightIndex == 4 then -- 扫荡
                    dotype = 2
                  elseif fightIndex == 5 then -- 进攻
                    dotype = 1
                  end
                  require "luascript/script/game/scene/gamedialog/medal/medalTroopsDialog"
                  local td=medalTroopsDialog:new(chapterIndex,selectIndex,self.selectedTabIndex,dotype,afterBattle)
                  local tbArr={}
                  local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,self.layerNum+1)
                  sceneGame:addChild(dialog,self.layerNum+1)
              end
              local passNum
              if self.selectedTabIndex == 0 then
                passNum = medalVoApi:getFuBenPassNum(chapterIndex,selectIndex)
              else
                passNum = medalVoApi:getFuBenForAcPassNum(chapterIndex,selectIndex)
              end
              if fightIndex == 4 and passNum < medalVoApi:getFuBenRaidNeedPassNum() then
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_raid_notTip"),28)
              elseif medalVoApi:getLeftFuBenNum() > 0 then
                  nextHandler()
              else -- 如果次数不足，则需要购买
                  local hasBuyNum = medalVoApi:getBuyNum()
                  local canBuyNum = medalVoApi:getFuBenMaxBuyNum()
                  if (canBuyNum-hasBuyNum)>0 then -- 可以购买
                      local useGems = medalVoApi:getFuBenBuyNumCost()
                      local function onConfirm()
                          -- 判断钻石是否足够
                          local needGem = useGems - playerVoApi:getGems()
                          if needGem>0 then
                              GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,useGems)
                          else
                              local function buyCallBack()
                                self:refreshNumLb()
                                nextHandler()
                              end
                              medalVoApi:buyFuBenNum(buyCallBack)
                          end
                      end
                      smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"), getlocal("medal_fuben_num_not_enough").."\n"..getlocal("medal_fuben_buyNum_prompt",{useGems,medalVoApi:getFuBenEachBuyNum(),hasBuyNum,canBuyNum}),nil,self.layerNum+1)
                  else -- 无法购买，无法扫荡
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_noCanFight"),28)
                  end
              end
            end
        end
        local raiditem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",fightHandler,100*chapterIndex + 4,getlocal("elite_challenge_raid_btn"),G_t8)
        raiditem:setScale(0.8)
        local raidMenu = CCMenu:createWithItem(raiditem)
        raidMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        raidMenu:setPosition(ccp(cellW-80,showH/2+35))
        cellBg:addChild(raidMenu)

        local fightitem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",fightHandler,100*chapterIndex + 5,getlocal("RankScene_attack"),G_t8)
        fightitem:setScale(0.8)
        local fightMenu = CCMenu:createWithItem(fightitem)
        fightMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        fightMenu:setPosition(ccp(cellW-80,showH/2-35))
        cellBg:addChild(fightMenu)

        if isActive == false then
          local function showLockTip( ... )
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_lockTip"),30)
          end
          local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),showLockTip)
          grayBgSp:setAnchorPoint(ccp(0.5,0.5))
          grayBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
          grayBgSp:setContentSize(cellBg:getContentSize())
          grayBgSp:setPosition(getCenterPoint(cellBg))
          grayBgSp:setIsSallow(true)
          cellBg:addChild(grayBgSp)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end

function medalFubenDialog:refreshNumLb()
  if self.numLb then
      local left = medalVoApi:getLeftFuBenNum()
      self.numLb:setString(tostring(left))
      if left > 0 then
        self.numLb:setColor(G_ColorWhite)
      else
        self.numLb:setColor(G_ColorRed)
      end
      self.challengeLb:setPosition(self.numLb:getPositionX() - self.numLb:getContentSize().width, self.numLb:getPositionY())
  end
end

function medalFubenDialog:update()
  self:refreshNumLb()
  self:addSchBar()
  self:clearListView()
  if self.tv then
    self.tv:reloadData()
  end
end

function medalFubenDialog:tabClickColor(idx)
end

--点击tab页签 idx:索引
function medalFubenDialog:tabClick(idx)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if idx == 1 then
        local activityVo = activityVoApi:getActivityVo("siren")
        if activityVo == nil or activityVoApi:isStart(activityVo) == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
            do return end
        end
    end
    if self.selectedTabIndex == idx then
        do return end
    end
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorSelected)
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorUnselected)
         end
    end
    local selectTb = G_clone(self.selectIndexTb)
    self.selectIndexTb = self.lastSelectIndexTb
    self.lastSelectIndexTb = selectTb
    self:clearListView()
    if self.tv then
        self.tv:reloadData()
    end

    if idx==1 then
      self.titleBg:setPosition(9999,0)
      self.tv:setPosition(99999,0)
      local function realSwitchSubTab(fn, data)
          local ret, sData = base:checkServerData(data)
          if ret == true and sData.data.siren then
              acSirenVoApi:updateData(sData.data.siren)
              
              self:showAcPanel()
          end
      end
      socketHelper:siren_refresh(realSwitchSubTab)
    else
      self:hideAcPanel()
    end
end

function medalFubenDialog:tvHandler(cell,idx,cellH)
    local vo=acSirenVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkgStr="public/ac_siren_bkg2.jpg"
    if vo.isJY==true then
      bkgStr="public/ac_siren_bkg1.jpg"
    end

    G_addSp_noPlist(cell, bkgStr, ccp(0,G_is5x(cellH-70,cellH-20)), {anchorCcp=ccp(0,1)})

    G_addScale9Sp(cell, ccp(G_VisibleSizeWidth*0.5,cellH-35), "ac_siren_bkg.png", CCRect(10, 1,1,1), CCSizeMake(G_VisibleSizeWidth,45*1.5),{anchorCcp=ccp(0.5,0.5)})
    local titleBkg = G_addSp(cell, ccp(G_VisibleSizeWidth*0.5,cellH-35), "acjtzksd_bkg2.png", {anchorCcp=ccp(0.5,0.5)})
    titleBkg:setScaleY(1.5)

    G_addAcTime(cell, vo.st, vo.et, ccp(titleBkg:getPositionX(),titleBkg:getPositionY()+10), {anchorCcp=ccp(0.5,0.5), type=1})

    G_addInfoBtn(cell, self.layerNum, ccp(G_VisibleSizeWidth-50, titleBkg:getPositionY()), 7, "ac_siren_info", {paramTb={{},{cfg.freeNum},{},{},{},{acSirenVoApi:getCurLevelCfg().luckUp}}})

    local titleTb,rdTb=acSirenVoApi:getShowRd()
    G_addGroup_showRewardBtn(cell, ccp(80, cellH-80), titleTb, rdTb, {anchorCcp=ccp(0.5,1),layerNum=self.layerNum, btnPic="ac_siren_gift.png", btnLb="",scale=0.8})

    local tlb=getlocal("ac_siren_shoRd_lb1",{vo.curlevel})
    if vo.isJY==true then
      tlb=getlocal("ac_siren_shoRd_lb2",{vo.curlevel})
    end
    G_addLb(cell, ccp(150,cellH-100), tlb, 22)

    G_addPro(cell, ccp(150, cellH-135), "ac_siren_pro.jpg", "ac_siren_proBkg.jpg", vo.hp, vo.total, {isShowLb=true})

    G_addLb(cell, ccp(G_VisibleSizeWidth*0.5+35,cellH-155), getlocal("ac_siren_shoRd_lb13",{math.ceil(vo.hp/vo.total*100)}), 22, {anchorCcp=ccp(0.5,1)})

    local function buyHandler()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.siren then
                local costNum=acSirenVoApi:getCurBuyCost()
                playerVoApi:setGems(playerVoApi:getGems()-costNum)

                G_dadian2("siren_buy",cfg.buyGet)
                acSirenVoApi:updateData(sData.data.siren)
                if self.tv2 then
                    self.tv2:reloadData()
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb9"),30)
            end
        end
        socketHelper:siren_buy(realSwitchSubTab)
    end

    local function buyNumFun()
        if acSirenVoApi:getCurBuyCost()==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb8"),30)
            return
        end

        self:showBuyPanel(1, buyHandler)
    end

    local function fightHandler(tag)
        local function refreshFun()
            if self.tv2 then
              self.tv2:reloadData()
            end
        end
        local function fightFun(isDef)
            local td = acSirenSetTankDialog:new(isDef, refreshFun, acSirenVoApi:costGold())
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverWarLocal_outbound"),true,self.layerNum);
            sceneGame:addChild(vd,self.layerNum)
        end
        if vo.lastNum<1 then
            self:showBuyPanel(1,buyNumFun)
        elseif tag==1 then
            fightFun(true)
        elseif tag==2 then
            self:showBuyPanel(2,fightFun)
        end
        
    end

    local posTb=ccp(G_VisibleSizeWidth*0.25,G_is5x(100,80))
    G_addSp(cell, ccp(posTb.x+50,posTb.y+5), "acup_plus.png", {anchorCcp=ccp(0,0),scale=0.8,callFun=buyNumFun,layerNum=self.layerNum})
    G_addLb(cell, ccp(posTb.x+22,posTb.y+8), getlocal("ac_siren_shoRd_lb3",{vo.lastNum}), G_getLS(22,18), {anchorCcp=ccp(1,0)})
    local btn=G_addBtn(cell, self.layerNum, posTb, getlocal("ac_siren_shoRd_lb4"), "ac_common_btn1.png", "ac_common_btn2.png", fightHandler, {anchorCcp=ccp(0.5,1), tag=1})

    local posTb2=ccp(G_VisibleSizeWidth*0.75,G_is5x(100,80))
    G_addSp(cell, ccp(posTb2.x-10,posTb2.y+5), "IconGold.png", {anchorCcp=ccp(1,0)})
    G_addLb(cell, ccp(posTb2.x-10,posTb2.y+5), acSirenVoApi:costGold(), 22, {anchorCcp=ccp(0,0)})
    local btn2=G_addBtn(cell, self.layerNum, posTb2, getlocal("ac_siren_shoRd_lb5"), "ac_common_btn3.png", "ac_common_btn4.png", fightHandler, {anchorCcp=ccp(0.5,1), tag=2})

    if vo.lastNum<1 then
        btn:setEnabled(false)
        btn2:setEnabled(false)
    end
end

function medalFubenDialog:showBuyPanel(type, callFun)
    local vo=acSirenVoApi:getAcVo()
    local cfg=vo.acCfg
    local tipStr=""
    local costNum=0
    local sd,td,tw,th=G_showNewDialog(self.layerNum, CCSizeMake(600, 350))

    local function sureHandler()
        sd:close()
        local function callFun2()
            callFun()
        end
        
        if type==1 then
          G_checkGem(costNum,getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,callFun2)
        else
          local function gotoChargeFun()
              G_goToDialog("gb",self.layerNum,true)
          end
          if playerVoApi:getGems()<costNum then
              smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, self.layerNum + 1)
          else
              callFun2()
          end
        end
    end
    local function cancelHandler()
        sd:close()
    end

    if type==1 then
        costNum=acSirenVoApi:getCurBuyCost()
        tipStr=getlocal("ac_siren_shoRd_lb6",{cfg.buyLimit-vo.buyNum, cfg.buyLimit, cfg.buyGet, costNum})
    else
        costNum=acSirenVoApi:costGold()
        tipStr=getlocal("ac_siren_shoRd_lb7",{costNum})
    end
    G_addWrapLb(td, ccp(tw*0.5,180), tipStr, 22, tw-30, {anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addBtn(td, self.layerNum, ccp(tw*0.25,10), getlocal("confirm"), "BtnOkSmall.png","BtnOkSmall_Down.png", sureHandler, {anchorCcp=ccp(0.5,0)})
    G_addBtn(td, self.layerNum, ccp(tw*0.75,10), getlocal("cancel"), "BtnOkSmall.png","BtnOkSmall_Down.png", cancelHandler, {anchorCcp=ccp(0.5,0)})
end

function medalFubenDialog:showAcPanel()
    self.titleBg:setPosition(9999,0)
    self.tv:setPosition(99999,0)

    if acSirenVoApi then
        local vo=acSirenVoApi:getAcVo()
        if vo then
            self.isToday=acSirenVoApi:isToday()
        end
    end

    if self.tv2==nil then
      CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acjtzksd.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acsiren.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acup.plist")
      CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
      CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

      local cellH=G_VisibleSizeHeight-160
      local len=1
      local function callFun(cell,idx,cellH)
          self:tvHandler(cell,idx,cellH)
      end
      local function callFun2(isMoved)
          self.isMoved = isMoved
      end
      self.tv2 = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
    end

    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
    end

    self.tv2:setPosition(0,0)
end

function medalFubenDialog:hideAcPanel()
    local posY = self.bgLayer:getContentSize().height-160
    self.titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.tv:setPosition(20,25)

    if self.panelLineBg then
       self.panelLineBg:setVisible(true)
    end

    if self.tv2 then
      self.tv2:setPosition(9999,0)
    end
end

function medalFubenDialog:tick()
    if self.dialogShowTs and self.dialogShowTs ~= G_getWeeTs(base.serverTime) then
        self.dialogShowTs = G_getWeeTs(base.serverTime)
        local function updateDialog()
          self:update()
        end
        medalVoApi:getFuBenInitData(updateDialog)
    end 

    if acSirenVoApi then
        local vo=acSirenVoApi:getAcVo()
        if vo then
            if self.isToday~=acSirenVoApi:isToday() then
                self.isToday=acSirenVoApi:isToday()
                if self.tv2 then
                  self.tv2:reloadData()
                end
            end
        end
    end
end

function medalFubenDialog:clearListView()
    if self.listViewTb then
      for k,v in pairs(self.listViewTb) do
        if v and v.dispose then
          v:dispose()
          self.listViewTb[k] = nil
        end
      end
    end
    self.listViewTb = {}
end

function medalFubenDialog:dispose()
    G_rp("public/acJjjg/acJjjgImages")
    G_rj("public/medal/medalFuBenBg.jpg")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acjtzksd.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acsiren.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acup.plist")

    self:clearListView()
    self.numLb = nil
    self.challengeLb = nil
    self.selectIndexTb = nil
    self.lastSelectIndexTb = nil
    self.dialogShowTs = nil
end




