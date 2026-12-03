acJlxyTab1 = {}

function acJlxyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/armyUniform/armyUniformImage3")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function acJlxyTab1:dispose()
    G_rp("public/armyUniform/armyUniformImage3")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acJlxyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acJlxyTab1:initTableView()
    local cfg = heroCollegeVoApi:getConfig()
    local botBg = G_addSp_noPlist(self.bgLayer,"public/acJlxy/ac_jlxy_bkg.jpg",ccp(0,G_SH-80),{anchorCcp=ccp(0,1),childNum=0})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-53, G_SH-187), 4, "ac_jlxy_info",{anchorCcp=ccp(0.5,0.5), childNum=4})

    -- 两个纯展示用的图片
    G_addSp(self.bgLayer,ccp(529, botBg:getPositionY()-112),"ac_jlxy_hat.png",{anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addOneEff(self.bgLayer, ccp(519, botBg:getPositionY()-119), 9, "ac_jlxy_eff_hat",{startIdx=0,scale = 1,delay=0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})
    G_addSp(self.bgLayer,ccp(102, botBg:getPositionY()-684),"ac_jlxy_telescope.png",{anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addOneEff(self.bgLayer, ccp(129, botBg:getPositionY()-716), 9, "ac_jlxy_eff_tele",{startIdx=0,scale = 1,delay=0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=3})

    local btnX = 55

    local pCfg, smda = heroCollegeVoApi:getDrawPropCfg()
    G_addItem(self.bgLayer,self.layerNum,ccp(btnX,G_SH-195),70,smda,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    local smdaNum = bagVoApi:getItemNumId(6666)
    self.smdaLb = G_addLb(self.bgLayer,ccp(85,G_SH-195),"x"..smdaNum,20,{anchorCcp=ccp(0,0.5)})

    -- 奖励预览
    local preview = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
        local report = cfg.pool
        local reward = FormatItem(report,true,true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),reward)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(btnX,G_SH-260),"","adj_icon_rewardPreview.png","adj_icon_rewardPreview.png",preview,{anchorCcp=ccp(0.5,0.5)})

    -- 抽奖记录
    local function showLog()
        local record={}
        local drawLog = heroCollegeVoApi:getDrawLog()
        for k,v in pairs(drawLog) do
            local reward=FormatItem(v[2])
            local color = {G_ColorWhite}
            local titleS = getlocal("activity_refitplan_chou_one")
            if #reward>1 then
                titleS = getlocal("activity_refitplan_chou_ten")
            end
            table.insert(record,{award=reward,desc=titleS,time=v.t,colorTb=color})
        end
        local function confirmHandler()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
    end
    local logBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(btnX,G_SH-325),"","adj_icon_record.png","adj_icon_record.png",showLog,{anchorCcp=ccp(0.5,0.5)})

    local proY = G_is5x(G_SH-850, G_SH-790)
    
    local progress = heroCollegeVoApi:getProgress()
    self.boxTip = G_addWrapLb(self.bgLayer,ccp(320,proY+30),getlocal("ac_jlxy_boxTip",{cfg.boxNeed-progress}),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center", childNum=6})
    
    AddProgramTimer(self.bgLayer,ccp(320,proY),21,22,progress.."/"..cfg.boxNeed,"ac_jlxy_progressBg.png","ac_jlxy_progress.png",23,nil,nil,nil,18,4)
    local cjPro = self.bgLayer:getChildByTag(21)
    self.cjPro = tolua.cast(cjPro,"CCProgressTimer")
    self.cjPro:setPercentage(progress/cfg.boxNeed*100)

    local cjProLb = self.cjPro:getChildByTag(22)
    self.cjProLb = tolua.cast(cjProLb,"CCLabelTTF")

    -- 宝箱
    local boxX = 540
    local function refreshFunc()
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
            return
        end
        self:refreshBoxRP()
    end
    local useBox = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJlxyBoxDialog"
        local sd=acJlxyBoxDialog:new(refreshFunc)
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,700))
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local boxSp = G_addBtn(self.bgLayer,self.layerNum,ccp(boxX, proY),"","ac_jlxy_box.png","ac_jlxy_box.png",useBox,{anchorCcp=ccp(0.5,0.5), childNum=5})
    
    -- 红点
    self.boxRedPoint = G_addScale9Sp(self.bgLayer, ccp(boxX+G_getW(boxSp)/2-10, proY+G_getH(boxSp)/2-15), "mainUiBottom_numTipBg.png",CCRect(11, 10, 1, 1), CCSizeMake(22, 22), {anchorCcp=ccp(0.5, 0.5), childNum=6})
    self.boxNumLb = G_addLb(self.boxRedPoint,getCenterPoint(self.boxRedPoint),"",20,{anchorCcp=ccp(0.5,0.5)})
    self:refreshBoxRP()

    self.effNode = CCNode:create()
    self.effNode:setAnchorPoint(ccp(0.5,0.5))
    self.effNode:setPosition(G_SW/2,G_SH-568)
    self.bgLayer:addChild(self.effNode)

    self:refreshDrawBtn()
end

-- 刷新宝箱红点展示状态
function acJlxyTab1:refreshBoxRP()
    local boxNum = heroCollegeVoApi:getBoxNum()
    if boxNum > 0 then
        self.boxNumLb:setString(boxNum)
        self.boxRedPoint:setVisible(true)
    else
        self.boxNumLb:setString("")
        self.boxRedPoint:setVisible(false)
    end
end

-- 刷新抽奖按钮状态
function acJlxyTab1:refreshDrawBtn()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 100), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, 155), {anchorCcp=ccp(0.5, 0), childNum=2, opacity=0})
    self.btnBg = btnBg

    local btnY = 70
    local iconY = 135
    local price = heroCollegeVoApi:getConfig("gem") -- 活动道具价格

    local danchou = function()
        local type = 1
        local choujiang = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData.data.hero and sData.data.hero.ainfo then
                        heroCollegeVoApi:formatData(sData.data.hero.ainfo)
                    end

                    G_dadian2("ac_jlxy_danchou",1)
                    if sData.data.lotteryGems then
                        playerVoApi:setGems(playerVoApi:getGems() - sData.data.lotteryGems)
                    end
                    if type == 1 then
                        bagVoApi:useItemNumId(6666,1)
                    end
                    self.smdaLb:setString("x"..bagVoApi:getItemNumId(6666))
                    if sData.data.bagReward then
                        FormatItem2(sData.data.bagReward,true,false)
                        if self.parent.initTab2 == true then
                            eventDispatcher:dispatchEvent("jlxy.refreshDb")
                        end
                    end
                    if sData.data.reward then
                        local cb = function()
                            self:afterCj(sData.data.reward,sData.data.changeTable)
                        end
                        local forceEnd = function()
                            self.effNode:stopAllActions()
                            self.effNode:removeAllChildrenWithCleanup(true)
                            self:afterCj(sData.data.reward,sData.data.changeTable)
                        end
                        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),forceEnd);
                        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-5)
                        local rect=CCSizeMake(640,G_VisibleSizeHeight)
                        touchDialogBg:setContentSize(rect)
                        touchDialogBg:setOpacity(1)
                        touchDialogBg:setPosition(ccp(0,0))
                        self.effNode:addChild(touchDialogBg);
                        self:danchouEff(cb)
                    end
                end
            end
            socketHelper:jlxy_lottery(1,cb)
        end
        local freeDrawNum = heroCollegeVoApi:getFreeDrawNum()
        if freeDrawNum > 0 then
            type = 0
            choujiang()
        else
            local smdaNum = bagVoApi:getItemNumId(6666)
            if smdaNum >=1 then
                type = 1
                choujiang()
            else
                type = 2
                local params = {}
                params.content = getlocal("ac_jlxy_xhzscj",{price,1})
                params.name = "ac_jlxy_cjts"
                if self:checkNeedPrompt(params.name)==true then
                    G_showDailyPromptSmallDialog(self.layerNum+1,params,choujiang)
                else
                    choujiang()
                end
            end
        end
    end
    local slc = function()
        local type = 1
        local choujiang = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData.data.hero and sData.data.hero.ainfo then
                        heroCollegeVoApi:formatData(sData.data.hero.ainfo)
                    end

                    G_dadian2("ac_jlxy_slc",1)
                    if sData.data.lotteryGems then
                        playerVoApi:setGems(playerVoApi:getGems() - sData.data.lotteryGems)
                    end
                    if type == 1 then
                        bagVoApi:useItemNumId(6666,10)
                    end
                    if type == 2 then
                        bagVoApi:useItemNumId(6666,bagVoApi:getItemNumId(6666))
                    end
                    self.smdaLb:setString("x"..bagVoApi:getItemNumId(6666))
                    if sData.data.bagReward then
                        FormatItem2(sData.data.bagReward,true,false)
                        if self.parent.initTab2 == true then
                            eventDispatcher:dispatchEvent("jlxy.refreshDb")
                        end
                    end
                    if sData.data.reward and sData.data.changeTable then
                        local cb = function()
                            self:afterCj(sData.data.reward,sData.data.changeTable)
                        end
                        local forceEnd = function()
                            self.effNode:stopAllActions()
                            self.effNode:removeAllChildrenWithCleanup(true)
                            self:afterCj(sData.data.reward,sData.data.changeTable)
                        end
                        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),forceEnd);
                        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-5)
                        local rect=CCSizeMake(640,G_VisibleSizeHeight)
                        touchDialogBg:setContentSize(rect)
                        touchDialogBg:setOpacity(1)
                        touchDialogBg:setPosition(ccp(0,0))
                        self.effNode:addChild(touchDialogBg);
                        self:slcEff(cb)
                    end
                end
            end
            socketHelper:jlxy_lottery(10,cb)
        end
        local smdaNum = bagVoApi:getItemNumId(6666)
        if smdaNum >=10 then
            type = 1
            choujiang()
        else
            type = 2
            local params = {}
            params.content = getlocal("ac_jlxy_xhzscj",{price*(10-smdaNum),10-smdaNum})
            params.name = "dialog_title_prompt"
            if self:checkNeedPrompt(params.name)==true then
                G_showDailyPromptSmallDialog(self.layerNum+1,params,choujiang)
            else
                choujiang()
            end
        end

    end
    local pCfg, smda = heroCollegeVoApi:getDrawPropCfg()
    local cjjPic1 = G_addItem(btnBg,self.layerNum,ccp(120,iconY),40,smda,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    local cjjPic2 = G_addItem(btnBg,self.layerNum,ccp(440,iconY),40,smda,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    local cjjNumLb1 = G_addLb(btnBg,ccp(170,iconY),"1",20,{anchorCcp=ccp(0,0.5)})
    local cjjNumLb2 = G_addLb(btnBg,ccp(490,iconY),"10",20,{anchorCcp=ccp(0,0.5)})
    
    local btnStr1, btnStr2 = getlocal("adjutant_get_btnLb", {1}), getlocal("adjutant_get_btnLb", {10})
    local btn1Pic, btn1PicDown = "newUI_btn8.png","newUI_btn8.png"
    local freeDrawNum = heroCollegeVoApi:getFreeDrawNum()
    if freeDrawNum> 0 then
        btnStr1 = getlocal("ac_cszx_bcmf")
        btn1Pic, btn1PicDown = "newUI_btn10.png","newUI_btn10.png"
        cjjPic1:setVisible(false)
        cjjNumLb1:setVisible(false)
    else
        cjjPic1:setVisible(true)
        cjjNumLb1:setVisible(true)
    end
    -- 单抽按钮
    local btnDrawOne, oneMenu, oneLb = G_addBtn(btnBg,self.layerNum,ccp(160,btnY),btnStr1,btn1Pic, btn1PicDown,danchou,{anchorCcp=ccp(0.5,0.5)})
    -- 连抽
    local btnDrawTen, tenMenu, tenLb = G_addBtn(btnBg,self.layerNum,ccp(480,btnY),getlocal("ac_jlxy_slc"),"newUI_btn8.png","newUI_btn8.png",slc,{anchorCcp=ccp(0.5,0.5)})

    -- 今日剩余抽奖次数
    local todayDrawTime = heroCollegeVoApi:getTodayDrawTime()
    local maxDrawNum = heroCollegeVoApi:getConfig("buyLimit")
    G_addWrapLb(btnBg,ccp(G_getW(btnBg)/2, 0),getlocal("activity_jjzz_lb5",{math.max(0, maxDrawNum-todayDrawTime), maxDrawNum}),G_getLS(20,16),G_getW(btnBg)-10,{anchorCcp=ccp(0.5,0),lbType="center",fColor=G_subTitleColor})

    if todayDrawTime >= maxDrawNum then
        btnDrawOne:setEnabled(false)
        btnDrawTen:setEnabled(false)
    end

    if G_isIPad(1,2) == 1 then
        btnBg:setPositionY(0)
    end
end

function acJlxyTab1:afterCj(reward,changeTb)
    local cfg = heroCollegeVoApi:getConfig()
    local smdaNum = bagVoApi:getItemNumId(6666)
    self.smdaLb:setString("x"..smdaNum)
    
    local progress = heroCollegeVoApi:getProgress()
    self.cjPro:setPercentage(progress/cfg.boxNeed*100)
    self.cjProLb:setString(progress.."/"..cfg.boxNeed)
    self.boxTip:setString(getlocal("ac_jlxy_boxTip",{cfg.boxNeed-progress}))
    -- 红点
    self:refreshBoxRP()

    self.effNode:removeAllChildrenWithCleanup(true)

    self:refreshDrawBtn()

    local rTb = {}
    for k, v in pairs(reward) do
        local rData = FormatItem(v)[1]
        table.insert(rTb, rData)

        if rData.type == "h" and rData.eType == "h" then
            G_refreshHeroData(rData)
        end
    end
    if self.parent and self.parent.bgLayer then
        local pCfg, pInfo = heroCollegeVoApi:getShopPropCfg()
        G_lotteryDisplayRewardAction(self.parent.bgLayer,self.layerNum+1,rTb, {showHeroFlicker = true, convertTb=changeTb, convertP=pInfo}) 
    end

    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acJlxyRewardDialog"
    -- local sd=acJlxyRewardDialog:new()
    -- G_dayin(reward)
    -- local dialog = sd:init(self.layerNum+1,CCSizeMake(G_SW,G_SH),self,reward,changeTb)
    -- sceneGame:addChild(dialog,self.layerNum+1)
end

function acJlxyTab1:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end

function acJlxyTab1:danchouEff(callback)
    local glow = function()
        G_addOneEff(self.effNode,ccp(-10,60),9,"ac_jlxy_glow_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE},delay=0.15})
    end
    local delay = CCDelayTime:create(0.5)
    local fy = function()
        G_addOneEff(self.effNode,ccp(-50,115),6,"ac_jlxy_fy1_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=false,blendInfo={GL_SRC_ALPHA, GL_ONE},callBack=callback,delay=0.2,childNum=0})
    end

    local arr = CCArray:create()
    arr:addObject(CCCallFunc:create(glow))
    arr:addObject(delay)
    arr:addObject(CCCallFunc:create(fy))
    local seq = CCSequence:create(arr)
    self.effNode:runAction(seq)
end

function acJlxyTab1:slcEff(callback)
    local page1,page2,page3
    local glow = function()
        G_addOneEff(self.effNode,ccp(-10,60),9,"ac_jlxy_glow_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE},delay=0.15,childNum=4})
    end
    local delay = CCDelayTime:create(1)
    local delay2 = CCDelayTime:create(1)
    local delay3 = CCDelayTime:create(0.8)
    
    local fy1 = function()
        G_addOneEff(self.effNode,ccp(-50,115),6,"ac_jlxy_fy1_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=false,blendInfo={GL_SRC_ALPHA, GL_ONE},delay=0.2,childNum=3})
    end
    local fy2 = function()
        G_addOneEff(self.effNode,ccp(-50,115),6,"ac_jlxy_fy2_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=false,blendInfo={GL_SRC_ALPHA, GL_ONE},delay=0.2,childNum=2})
    end
    local fy3 = function()
        G_addOneEff(self.effNode,ccp(-50,115),6,"ac_jlxy_fy3_",{anchorCcp=ccp(0.5,0.5),startIdx=0,isOne=true,scale=2,isblend=false,blendInfo={GL_SRC_ALPHA, GL_ONE},callBack=callback,delay=0.2,childNum=1})
    end

    local arr = CCArray:create()
    arr:addObject(CCCallFunc:create(glow))
    arr:addObject(delay)
    arr:addObject(CCCallFunc:create(fy1))
    arr:addObject(delay2)
    arr:addObject(CCCallFunc:create(fy2))
    arr:addObject(delay3)
    arr:addObject(CCCallFunc:create(fy3))
    local seq = CCSequence:create(arr)
    self.effNode:runAction(seq)
end