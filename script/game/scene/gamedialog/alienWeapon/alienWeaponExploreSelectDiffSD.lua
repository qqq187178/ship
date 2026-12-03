alienWeaponExploreSelectDiffSD=newSmallDialog:new()

function alienWeaponExploreSelectDiffSD:new(seaId,parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.seaId = seaId
    nc.parent = parent

	return nc
end

function alienWeaponExploreSelectDiffSD:disposeOther()

end

function alienWeaponExploreSelectDiffSD:initContent()
    local seaId = self.seaId
    -- 选择的难度等级 默认是1
    local selectDiffLevel = 1 
    -- 奖励背景(容器)
    local rewardBgSp = nil
    -- 显示奖励  更换难度  奖励重新刷新
    local function showRewardTv()
        -- 移除已经有的
        if rewardBgSp~=nil then
            rewardBgSp:removeFromParentAndCleanup(true)
            rewardBgSp = nil
        end

        -- tv的背景
        rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
        rewardBgSp:setContentSize(CCSizeMake(self.dialogWidth-40,210))
        rewardBgSp:setAnchorPoint(ccp(0,0))
        rewardBgSp:setPosition(ccp(20,135))
        self.bgLayer:addChild(rewardBgSp,2)

        -- 可能获得：
        local rewardLb = GetTTFLabel(getlocal("alienWeapon_explore_reward"),G_t4)
        rewardLb:setAnchorPoint(ccp(0,0.5))
        rewardLb:setPosition(ccp(10,rewardBgSp:getContentSize().height-20))
        -- rewardLb:setColor(G_ColorYellowPro)
        rewardBgSp:addChild(rewardLb,1)

        local rewardCfg = alienWeaponSecretSeaCfg.doneClientReward[seaId]
        if alienWeaponStoneVoApi:checkFuncOpen()==true then
            rewardCfg = alienWeaponSecretSeaCfg.doneClientReward2[seaId]
        end
        local rewardData = rewardCfg[selectDiffLevel]
        -- 遍历任务奖励
        if rewardData and SizeOfTable(rewardData)>0 then
            -- 奖励格式化
            local rewardTb = FormatItem(rewardData,nil,true)
            -- 奖励数量
            local rewardNum = SizeOfTable(rewardTb)
            if rewardNum<5 then
                -- 显示奖励
                for k,v in pairs(rewardTb) do
                    local iconSp = G_getItemIcon(v,100,true,self.layerNum,nil,nil,nil,nil,nil,true)
                    iconSp:setAnchorPoint(ccp(0,0.5))
                    iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    rewardBgSp:addChild(iconSp,1)
                end
            else
                local cellWidth = 120
                local cellHeight = 100
                local tv
                local function tvCallBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return rewardNum
                    elseif fn=="tableCellSizeForIndex" then
                        local tmpSize=CCSizeMake(cellWidth,cellHeight)
                        return  tmpSize
                    elseif fn=="tableCellAtIndex" then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()

                        local award = rewardTb[idx+1]
                        local function checkIsScrolled()
                            if tv and tv:getIsScrolled()==true then
                                return false
                            end
                        end
                        local iconSp = G_getItemIcon(award,cellHeight,true,self.layerNum,checkIsScrolled,nil,nil,nil,nil,true)
                        iconSp:setAnchorPoint(ccp(0.5,0))
                        iconSp:setPosition(ccp(cellWidth/2,0))
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        cell:addChild(iconSp,1)
                        
                        return cell
                    elseif fn=="ccTouchBegan" then
                        isMoved=false
                        return true
                    elseif fn=="ccTouchMoved" then
                        isMoved=true
                    elseif fn=="ccTouchEnded"  then
                    end
                end
                local tvW, tvX, tvY = rewardBgSp:getContentSize().width-10, 5, (rewardBgSp:getContentSize().height-141)/2
                local hd=LuaEventHandler:createHandler(tvCallBack)
                tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(tvW,cellHeight),nil)
                tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                tv:setPosition(ccp(tvX,tvY))
                tv:setMaxDisToBottomOrTop(120)
                rewardBgSp:addChild(tv,1)

                -- 防止点穿
                local touchBlockTop=G_addScale9Sp(rewardBgSp, ccp(tvX, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, cellHeight), {anchorCcp=ccp(1,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
                local touchBlockBottom=G_addScale9Sp(rewardBgSp, ccp(tvX+tvW, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, cellHeight), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

            end
        end
    end

    -- 初始化奖励
    showRewardTv()

    local startPosY = self.dialogHeight - 120

    local addStr=""
    if G_isLongLanguage() then
      addStr=" "
    end
    -- 选择难度
    local selectDiffLb = GetTTFLabel(getlocal("dailyAnswer_tab1_btn")..addStr..getlocal("alienWeapon_explore_diff"),G_t4)
    selectDiffLb:setAnchorPoint(ccp(0,0.5))
    selectDiffLb:setPosition(ccp(30,startPosY))
    selectDiffLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(selectDiffLb,2)

    -- 当前解锁的最大难度等级
    local unlockDiffLevel = alienWeaponExploreVoApi:getSeaUnlockDiff(seaId)
    -- 按钮item数组
    local menuArray = CCArray:create()
    -- 存储按下状态的精灵
    local checkBoxTb = {}
    for k=1,alienWeaponSecretSeaCfg.difficult do

        local function selectDifficultyHandler(tag)
            PlayEffect(audioCfg.mouseClick)
            local diffLevel = tag%100
            if diffLevel>unlockDiffLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_explore_diff_lock",{getlocal("heroTrial_difficulty2_"..(diffLevel-1)),alienWeaponExploreVoApi:getNeedExploreNum(seaId,diffLevel)}),30)
                do return end
            end
            -- 选择有变化
            if diffLevel~=selectDiffLevel then
                -- 更新选择难度等级
                selectDiffLevel = diffLevel
                -- 显示选中状态
                for m,n in pairs(checkBoxTb) do
                    if n.setVisible then
                        if m==selectDiffLevel then
                            n:setVisible(true)
                        else
                            n:setVisible(false)
                        end
                    end
                end
                -- 刷新奖励
                showRewardTv()
            end
            -- 引导下一步
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==20)then
                otherGuideMgr:toNextStep(21)
            end
        end
        local btnPicName = "explore_diff_btn_"..k..".png"
        local btnPicNameDown = "explore_diff_btn_"..k.."_down.png"
        -- 未解锁更换图片
        if k>unlockDiffLevel then
            btnPicName = "explore_diff_btn_lock.png"
            btnPicNameDown = btnPicName
        end
        local diffItem = GetButtonItem(btnPicName,btnPicNameDown,btnPicNameDown,selectDifficultyHandler)
        diffItem:setAnchorPoint(ccp(0.5,0.5))
        diffItem:setPosition(ccp(100+190*(k-1),selectDiffLb:getPositionY()-115))
        diffItem:setTag(100+k) -- 防坑，有些子精灵tag123被占
        menuArray:addObject(diffItem)

        -- 选中状态
        local checkBoxSp = CCSprite:createWithSpriteFrameName("explore_diff_btn_"..k.."_down.png")
        checkBoxSp:setAnchorPoint(ccp(0.5,0.5))
        checkBoxSp:setPosition(getCenterPoint(diffItem))
        if k==unlockDiffLevel then
            checkBoxSp:setVisible(true)
            selectDiffLevel = unlockDiffLevel
        else
            checkBoxSp:setVisible(false)
        end
        diffItem:addChild(checkBoxSp,1)
        -- 存储 用于更新状态
        checkBoxTb[k] = checkBoxSp

        -- 难度
        local diffLb = GetTTFLabel(getlocal("heroTrial_difficulty2_"..k),G_t11)
        diffLb:setAnchorPoint(ccp(0.5,0.5))

        local diffSp = LuaCCScale9Sprite:createWithSpriteFrameName("explore_word_bg.png",CCRect(64,14,2,2),function()end)
        local bgSize = CCSizeMake(128,30)
        if bgSize.width<diffLb:getContentSize().width then
            bgSize.width = diffLb:getContentSize().width
        end
        if bgSize.height<diffLb:getContentSize().height then
            bgSize.height = diffLb:getContentSize().height
        end
        diffSp:setContentSize(bgSize)
        diffSp:setAnchorPoint(ccp(0.5,0.5))
        diffSp:setPosition(ccp(diffItem:getPositionX(),diffItem:getPositionY()-95))
        self.bgLayer:addChild(diffSp,2)

        diffLb:setPosition(getCenterPoint(diffSp))
        diffSp:addChild(diffLb,1)
    end
    local diffMenu = CCMenu:createWithArray(menuArray)
    diffMenu:setPosition(ccp(0,0))
    diffMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(diffMenu,2)

    -- 进入海域，准备选择海岛探索
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function selectCallBack()
            -- 显示选择海域的海岛
            alienWeaponExploreVoApi:showAlienWeaponExploreDialog()
            -- 关闭选择海域的界面
            if self.parent and self.parent.close then
                self.parent:close()
            end
        end
        alienWeaponExploreVoApi:selectSeaAndDifficult(selectCallBack,seaId,selectDiffLevel)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("allianceWar_enter"),25)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth/2,75))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(sureMenu,2) 
    
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==19)then
        otherGuideMgr:toNextStep(20)
    end
end