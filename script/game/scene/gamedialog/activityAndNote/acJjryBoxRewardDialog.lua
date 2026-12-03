acJjryBoxRewardDialog=newSmallDialog:new()

function acJjryBoxRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    self.rewardPreviewData = {}
    nc.addTableViewForbidSp = true -- 增加屏蔽层
    nc.tvForbidCfg = { {nc.dialogHeight - 50, 15}, 8}
	return nc
end

function acJjryBoxRewardDialog:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local tvH = self.dialogHeight - 50
    self.rewardPreviewData = acJjryVoApi:getBoxRewardPreViewData(self.dataTb.idx)
    self.vo = acJjryVoApi:getAcVo()
    self.cfg = self.vo.acCfg.gift2List[self.dataTb.idx]
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 65),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,65))
    self.bgLayer:addChild(self.tv)

    local function getBtnReward()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:createBuyBtn()
    end

    local getBtn,getBtnMenu,getBtnLb= G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,50),"","newUI_btn4.png","newUI_btn4.png",getBtnReward,{anchorCcp = ccp(0.5,0.5)})
    getBtn:setSelectedImage(nil)
    local state = acJjryVoApi:checkGiftState(self.cfg)
    if state == 1 then         --1免费 2未购买 3可领取 
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        getBtn:setNormalImage(spNormal)
        getBtnLb:setString(getlocal("daily_lotto_tip_2"))
    elseif state == 2 then      
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn4.png")
        getBtn:setNormalImage(spNormal)
        local costStr = acJjryVoApi:getGiftRMB(self.cfg)
        getBtnLb:setString(costStr)
    elseif state == 3 then
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        getBtn:setNormalImage(spNormal)
        getBtnLb:setString(getlocal("aiTroops_lb16"))
    elseif state == 4 then
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        getBtn:setNormalImage(spNormal)
        getBtn:setEnabled(false)
        getBtnLb:setString(getlocal("hasBuy"))
    end

end

function acJjryBoxRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.rewardPreviewData)==nil)then
            return 0
        end
        return #self.rewardPreviewData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth, 135)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local index = idx + 1
        local cellData = self.rewardPreviewData[index]
        local bgWidth = 524
        if cellData then
            local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
            bkg:setAnchorPoint(ccp(0.5, 0.5))
            bkg:setContentSize(CCSize(bgWidth,130))
            bkg:setPosition(ccp(self.dialogWidth / 2, 130 / 2))
            local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
            local str = getlocal("ac_jjry_reward_tips")
            local sc9 = "ac_jjry_r_f.png"
            if index > 1 then
                sc9 = "ac_ftyx_fsc9.png"
                str = getlocal("ac_jjry_reward_title",{self.cfg.loginDays[index - 1]})
            end
            local tif = LuaCCScale9Sprite:createWithSpriteFrameName(sc9, CCRect(32.5, 10, 1, 10),function()end)
            tif:setAnchorPoint(ccp(0.5,1))
            tif:setPosition(bW / 2,bH)
            tif:setContentSize(CCSize(260,30))
            bkg:addChild(tif)
            cell:addChild(bkg)
            local tx,ty = 130,15
            local title = G_addWrapLb(tif, ccp(tx,ty),str,G_getLS(22,18),260,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
            local rd = FormatItem(cellData, nil, true)
            local size = SizeOfTable(rd)
            local posXTb = G_getIconSequencePosx(2,110,self.dialogWidth / 2,size)
            for key, value in pairs(rd) do
                local icon,iconScale = G_getItemIcon(value,80,true,self.layerNum)
                local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
                icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                icon:setPosition(ccp(posXTb[key],bH / 2 - 15))
                bkg:addChild(icon)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
            end
           
            return cell
        end
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJjryBoxRewardDialog:createBuyBtn()
    local idx = self.dataTb.idx
    local curConfig = self.vo.acCfg.gift2List[idx]
    local state = acJjryVoApi:checkGiftState(curConfig)
    if state == 1 or state == 3 then        --免费或者领取
        local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jjry.reward then
                local nums = acJjryVoApi:getGiftInformation(idx,1)
                if nums == nil or nums == "" then 
                    acJjryVoApi:setGiftInformation(idx, 0,1)
                else
                    acJjryVoApi:setGiftInformation(idx, nums - 1,1)
                end
                -- 奖励提示 --                    
                local itemInfo = FormatItem(sData.data.jjry.reward)
                G_dayin(itemInfo)
                local showTb = {}
                for k, v in pairs(itemInfo) do
                    if v.type == "jszlg" then
                        local acVo = activityVoApi:getActivityVo("jszlg")
                        if acVo and activityVoApi:isStart(acVo) == true then
                            if v.key == "p98" or v.key == "p99" then
                            else
                                local keyLen = string.len(v.key)
                                if keyLen >= 4 then
                                    acJszlgVoApi:showFormulaDialog(self.layerNum+1, v.key)
                                else
                                    table.insert(showTb, v)
                                    G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                end
                            end
                        end
                    else
                        table.insert(showTb, v)
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                G_showRewardTip(showTb,true)
                G_dadian2("ac_jjry_giftId_"..curConfig.gfId,1)
                self:refreParentRedPoint()
                self.vo:updateSpecialData(sData.data.jjry) 
                self:updateData()
            end
        end
        socketHelper:jjry_zgreward(curConfig.gfId,ttcallFun)
    elseif state == 2 then
        local nums = acJjryVoApi:getGiftInformation(idx,1)
        if nums == nil or nums == "" then 
            acJjryVoApi:setGiftInformation(idx, 1,1)
        else
            acJjryVoApi:setGiftInformation(idx, nums + 1,1)
        end
        if G_curPlatName()=="0" then 
            -- ------- 直购测试接口 --------
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData then
                    self:updateData()
                end
            end
            local parStr=(zgmatchCfg.jjry  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
            self:refreParentRedPoint()
            socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
            ----- 直购测试接口 --------
        else
            local parStr=(zgmatchCfg.jjry  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
            if G_isZhCN() == false then
                parStr=(zgmatchCfg.jjry + curConfig.rechargeGER - 1).."_"..curConfig.gfId
                self:refreParentRedPoint()
                G_goZeroPay(curConfig.rechargeGER, parStr, self.layerNum)
                self:updateData()
            else
                self:refreParentRedPoint()
                vipVoApi:gotoRecharge_forZeroPay(curConfig.rechargeCN, parStr)
                self:updateData()
            end
        end
    end
end

function acJjryBoxRewardDialog:refreParentRedPoint()
    eventDispatcher:dispatchEvent("jjry.redPoint")
end

function acJjryBoxRewardDialog:updateData()
    if self.dataTb and  self.dataTb.parent then
        self.dataTb.parent:close()
    end
    eventDispatcher:dispatchEvent("jjry.close")
    self:close()
    -- local function jjryRefreshCallBack(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.jjry then
    --         acJjryVoApi:updateData(sData.data.jjry)
    --         if self.dataTb.okFunc then
    --             self.dataTb.okFunc()
    --         end
    --         self:refreParentRedPoint()
    --         self:close()
    --     end
    -- end
    -- socketHelper:jjry_refresh(jjryRefreshCallBack)
end

function acJjryBoxRewardDialog:dispose()
   
end




