acCszxTab1 = {}

function acCszxTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acCszxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acCszxTab1:initTableView()
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    local bg = G_addSp(self.bgLayer,ccp(0,G_SH-160),"ac_cszx_bg.png",{anchorCcp=ccp(0,1)})
    
    local zzs = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-511),"ac_cszx_zzs.png",{anchorCcp=ccp(0.5,0.5)})
    self.zz = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-511),"ac_cszx_zz.png",{anchorCcp=ccp(0.5,0)})
    if G_isIPad(1,2) == 1 then
        zzs:setPosition(G_SW/2,450)
        self.zz:setPosition(G_SW/2,450)
    end

    local stopCK = function()
        self.zz:stopAllActions()
        if self.cjResult ~= nil then
            FormatItem2(self.cjResult,true,true)
            self.cjResult = nil
            self.stopBtn:setVisible(false)
            self.zz:setRotation((self.rewardIdx-1)*36)
        end
    end
    self.stopBtn = G_addBtn(self.bgLayer,self.layerNum+2,ccp(0,0),"","ac_cszx_bg.png","ac_cszx_bg.png",stopCK,{anchorCcp=ccp(0,0)})
    self.stopBtn:setOpacity(1)
    self.stopBtn:setVisible(false)
    local poolPosTb = {
        ccp(G_SW/2,G_SH-281),
        ccp(G_SW/2+129,G_SH-323),
        ccp(G_SW/2+228,G_SH-433),
        ccp(G_SW/2+228,G_SH-569),
        ccp(G_SW/2+129,G_SH-679),
        ccp(G_SW/2,G_SH-721),
        ccp(G_SW/2-129,G_SH-679),
        ccp(G_SW/2-228,G_SH-569),
        ccp(G_SW/2-228,G_SH-433),
        ccp(G_SW/2-129,G_SH-323),
    }
    if G_isIPad(1,2) == 1 then
        poolPosTb = {
            ccp(G_SW/2,855-176),
            ccp(G_SW/2+129,813-176),
            ccp(G_SW/2+228,703-176),
            ccp(G_SW/2+228,567-176),
            ccp(G_SW/2+129,457-176),
            ccp(G_SW/2,415-176),
            ccp(G_SW/2-129,457-176),
            ccp(G_SW/2-228,567-176),
            ccp(G_SW/2-228,703-176),
            ccp(G_SW/2-129,813-176),
        }
    end
    local rewardPool = FormatItem(cfg.p1,nil,true)
    G_dayin(rewardPool)
    for k,v in pairs(rewardPool) do
        G_addItem(self.bgLayer,self.layerNum,poolPosTb[k],80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,isNoBg=true})
    end

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, "ac_cszx_info",{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(100,G_SH-786),"ac_cszx_dbdi.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(60,G_SH-786),60,FormatItem(cfg.dropProp)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    local addFun = function()
        self.parent:tabClick(1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(170,G_SH-786),"","ac_cszx_add.png","ac_cszx_add.png",addFun,{anchorCcp=ccp(0.5,0.5)})

    self.cjjNum = 0
    if vo and vo.cjj then
        self.cjjNum = vo.cjj
    end
    self.cjjNumLb = G_addLb(self.bgLayer,ccp(130,G_SH-786),self.cjjNum,16,{anchorCcp=ccp(0,0.5)})
    local log = function()
        print("展示抽奖记录")
        if vo and vo.cjLog then
            local record={}
            for k,v in pairs(vo.cjLog) do
                -- local ad = v[2]
                --    reward=FormatItem(ad)
                local reward=FormatItem(v.reward)
                local color = {G_ColorWhite}
                local titleS = getlocal("activity_refitplan_chou_one")
                table.insert(record,{award=reward,desc=titleS,time=v.t,colorTb=color})
            end
            -- local function sortFunc(a,b)
            --     if a and b and a.time and b.time then
            --         return tonumber(a.time)>tonumber(b.time)
            --     end
            -- end
            -- table.sort(record,sortFunc)
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cszx_wjxcj"),28)
        end
    end
    local preview = function()
        print("奖励预览")
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"

        local report = cfg.p1
        local reward = FormatItem(report,true,true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),reward)
    end
    self.logBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(80,G_SH-300),"","ac_cszx_log.png","ac_cszx_log.png",log,{anchorCcp=ccp(0.5,0.5)})

    self.preBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-80,G_SH-300),"","ac_cszx_reward.png","ac_cszx_reward.png",preview,{anchorCcp=ccp(0.5,0.5)})
    
    self.progress = 0
    if vo and vo.progress then
        self.progress = vo.progress
    end
    AddProgramTimer(self.bgLayer,ccp(320,G_SH-816),21,22,self.progress.."/"..cfg.giftNeed,"ac_cszx_progressBg.png","ac_cszx_progress.png",23,nil,nil,nil,18)
    local cjPro = self.bgLayer:getChildByTag(21)
    self.cjPro = tolua.cast(cjPro,"CCProgressTimer")
    self.cjPro:setPercentage(self.progress/cfg.giftNeed*100)

    local cjProLb = self.cjPro:getChildByTag(22)
    self.cjProLb = tolua.cast(cjProLb,"CCLabelTTF")

    local baodi = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCszxRewardDialog"
        local openDialog=acCszxRewardDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 350),self)
        sceneGame:addChild(sd,self.layerNum+1)
    end
    self.baodiBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(540,G_SH-816),"","ac_cszx_box.png","ac_cszx_box.png",baodi,{anchorCcp=ccp(0.5,0.5)})
    self.lock = G_addSp(self.bgLayer,ccp(540,G_SH-816),"ac_cszx_lock.png",{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.unlockBaodi == true then
        self.lock:setVisible(false)
    end
    self.baodiLb = G_addLb(self.bgLayer,ccp(540,G_SH-856),"x"..vo.boxNum,18,{anchorCcp=ccp(0.5,0.5)})

    self.zsPic1 = G_addSp(self.bgLayer,ccp(150,G_SH-916),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.cjjPic1 = G_addItem(self.bgLayer,self.layerNum,ccp(150,G_SH-916),80,FormatItem(cfg.dropProp)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})

    self.zsPic2 = G_addSp(self.bgLayer,ccp(450,G_SH-916),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.cjjPic2 = G_addItem(self.bgLayer,self.layerNum,ccp(450,G_SH-916),80,FormatItem(cfg.dropProp)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})

    self.numLb1 = G_addLb(self.bgLayer,ccp(180,G_SH-916),"1",20,{anchorCcp=ccp(0,0.5)})
    self.numLb2 = G_addLb(self.bgLayer,ccp(480,G_SH-916),"10",20,{anchorCcp=ccp(0,0.5)})

    self.zsPic1:setVisible(self.cjjNum == 0)
    self.cjjPic1:setVisible(self.cjjNum >= 1)
    self.zsPic2:setVisible(self.cjjNum < 10)
    self.cjjPic2:setVisible(self.cjjNum >= 10)

    self.zkGemLb1 = G_addLb(self.bgLayer,ccp(190,G_SH-886),""..cfg.gemCost[1],20,{anchorCcp=ccp(0.5,0.5)})
    self.zkGemLb2 = G_addLb(self.bgLayer,ccp(490,G_SH-886),""..cfg.gemCost10[1],20,{anchorCcp=ccp(0.5,0.5)})
    self.redLine1 = G_addSp(self.bgLayer,ccp(190,G_SH-886),"ac_cszx_redline.png",{anchorCcp=ccp(0.5,0.5)})
    self.redLine2 = G_addSp(self.bgLayer,ccp(490,G_SH-886),"ac_cszx_redline.png",{anchorCcp=ccp(0.5,0.5)})
    if G_isIPad(1,2) == 1 then
        self.zsPic1:setPositionY(G_SH-875)
        self.cjjPic1:setPositionY(G_SH-875)
        self.zsPic2:setPositionY(G_SH-875)
        self.cjjPic2:setPositionY(G_SH-875)
        self.numLb1:setPositionY(G_SH-875)
        self.numLb2:setPositionY(G_SH-875)
        self.zkGemLb1:setPositionY(G_SH-850)
        self.zkGemLb2:setPositionY(G_SH-850)
        self.redLine1:setPositionY(G_SH-850)
        self.redLine2:setPositionY(G_SH-850)
    end
    self.openZk = false
    if vo and vo.openZk then
        self.openZk = vo.openZk
    end

    if self.cjjNum == 0 then
        if self.openZk == true then
            self.numLb1:setString(cfg.gemCost[2])
            self.zkGemLb1:setVisible(true)
            self.redLine1:setVisible(true)
        else
            self.numLb1:setString(cfg.gemCost[1])
            self.zkGemLb1:setVisible(false)
            self.redLine1:setVisible(false)
        end
    else
        self.zkGemLb1:setVisible(false)
        self.redLine1:setVisible(false)
        self.numLb1:setString("1")
    end
    if self.cjjNum < 10 then
        if self.openZk == true then
            self.numLb2:setString(cfg.gemCost10[2])
            self.zkGemLb2:setVisible(true)
            self.redLine2:setVisible(true)
        else
            self.numLb2:setString(cfg.gemCost10[1])
            self.zkGemLb2:setVisible(false)
            self.redLine2:setVisible(false)
        end
    else
        self.zkGemLb2:setVisible(false)
        self.redLine2:setVisible(false)
        self.numLb2:setString("10")
    end

    local function refreshEventListener(event,data)
        self:refreshCjj(event,data)
    end
    self.eventListener = refreshEventListener
    eventDispatcher:addEventListener("cszx.refreshCjj",refreshEventListener)

    local danchou = function()
        local type
        local function choujiang()
            local cb = function(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret == true and sData.data.cszx then
                    acCszxVoApi:updateData(sData.data.cszx)
                    self.cjPro:setPercentage(vo.progress/cfg.giftNeed*100)
                    self.cjProLb:setString(vo.progress.."/"..cfg.giftNeed)
                    self.cjjNumLb:setString(vo.cjj)
                    self.cjjNum = vo.cjj
                    self.zsPic1:setVisible(self.cjjNum == 0)
                    self.cjjPic1:setVisible(self.cjjNum >= 1)
                    self.zsPic2:setVisible(self.cjjNum < 10)
                    self.cjjPic2:setVisible(self.cjjNum >= 10)
                    if type==2 then
                        playerVoApi:setGems(playerVoApi:getGems() - (vo.openZk and cfg.gemCost[2] or cfg.gemCost[1]))
                    end
                
                    if self.cjjNum == 0 then
                        if self.openZk == true then
                            self.numLb1:setString(cfg.gemCost[2])
                            self.zkGemLb1:setVisible(true)
                            self.redLine1:setVisible(true)
                        else
                            self.numLb1:setString(cfg.gemCost[1])
                            self.zkGemLb1:setVisible(false)
                            self.redLine1:setVisible(false)
                        end
                    else
                        self.zkGemLb1:setVisible(false)
                        self.redLine1:setVisible(false)
                        self.numLb1:setString("1")
                    end
                    if self.cjjNum < 10 then
                        if self.openZk == true then
                            self.numLb2:setString(cfg.gemCost10[2])
                            self.zkGemLb2:setVisible(true)
                            self.redLine2:setVisible(true)
                        else
                            self.numLb2:setString(cfg.gemCost10[1])
                            self.zkGemLb2:setVisible(false)
                            self.redLine2:setVisible(false)
                        end
                    else
                        self.zkGemLb2:setVisible(false)
                        self.redLine2:setVisible(false)
                        self.numLb2:setString("10")
                    end
                    self.baodiLb:setString("x"..vo.boxNum)
                    if self.parent.initTab2 == true then
                        eventDispatcher:dispatchEvent("cszx.refreshDqjd")
                    end

                    self:updateFreeBtn()

                    if sData.data.cszx.reward then
                        self.cjResult = sData.data.cszx.reward
                    end  
                    if sData.data.cszx.rewardIndex then
                        self.rewardIdx = sData.data.cszx.rewardIndex[#sData.data.cszx.rewardIndex]
                        local rotates = CCArray:create()
                        for k,v in pairs(sData.data.cszx.rewardIndex) do
                            local rotate = CCRotateTo:create(1,(v-1)*36+1080)
                            rotates:addObject(rotate)
                            local showEff = function()
                                local eff = G_addOneEff(self.bgLayer,poolPosTb[v],20,"ac_cszx_eff",{anchorCcp=ccp(0.5,0.5),startIdx=11,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                eff:setRotation((v-1)*36)
                            end
                            local effFunc = CCCallFunc:create(showEff)
                            rotates:addObject(effFunc)
                            local delay = CCDelayTime:create(0.5)
                            rotates:addObject(delay)
                        end
                        local showFun = function()
                            if sData.data.cszx.reward then
                                FormatItem2(sData.data.cszx.reward,true,true)
                                self.cjResult = nil
                                self.stopBtn:setVisible(false)
                            end  
                        end
                        local call = CCCallFunc:create(showFun)
                        rotates:addObject(call)
                        local seq = CCSequence:create(rotates)

                        self.stopBtn:setVisible(true)
                        self.zz:runAction(seq)
                        G_dadian2("ac_cszx_dc",1)
                    end
                end
            end
            socketHelper:cszx_lottery(type,1,cb)
        end
        
        if vo.freeNum > 0 then
            type = 0
            choujiang()
        else
            if self.cjjNum > 0 then
                type = 1
                choujiang()
            else
                type = 2
                local params = {}
                params.content = getlocal("ac_cszx_xhzscj",{(vo.openZk and cfg.gemCost[2] or cfg.gemCost[1]),1})
                params.name = "ac_cszx_cjts"
                if self:checkNeedPrompt(params.name)==true then
                    G_showDailyPromptSmallDialog(self.layerNum+1,params,choujiang)
                else
                    choujiang()
                end
            end
        end
        
    end
    local slc = function()
        local type
        local function choujiang()
            local cb = function(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret == true and sData.data.cszx then
                    acCszxVoApi:updateData(sData.data.cszx)
                    self.cjPro:setPercentage(vo.progress/cfg.giftNeed*100)
                    self.cjProLb:setString(vo.progress.."/"..cfg.giftNeed)
                    self.cjjNumLb:setString(vo.cjj)
                    self.baodiLb:setString("x"..vo.boxNum)
                    self.cjjNum = vo.cjj
                    self.zsPic1:setVisible(self.cjjNum == 0)
                    self.cjjPic1:setVisible(self.cjjNum >= 1)
                    self.zsPic2:setVisible(self.cjjNum < 10)
                    self.cjjPic2:setVisible(self.cjjNum >= 10)
                    if type==2 then
                        playerVoApi:setGems(playerVoApi:getGems() - (vo.openZk and cfg.gemCost10[2] or cfg.gemCost10[1]))
                    end
                
                    if self.cjjNum == 0 then
                        if self.openZk == true then
                            self.numLb1:setString(cfg.gemCost[2])
                            self.zkGemLb1:setVisible(true)
                            self.redLine1:setVisible(true)
                        else
                            self.numLb1:setString(cfg.gemCost[1])
                            self.zkGemLb1:setVisible(false)
                            self.redLine1:setVisible(false)
                        end
                    else
                        self.zkGemLb1:setVisible(false)
                        self.redLine1:setVisible(false)
                        self.numLb1:setString("1")
                    end
                    if self.cjjNum < 10 then
                        if self.openZk == true then
                            self.numLb2:setString(cfg.gemCost10[2])
                            self.zkGemLb2:setVisible(true)
                            self.redLine2:setVisible(true)
                        else
                            self.numLb2:setString(cfg.gemCost10[1])
                            self.zkGemLb2:setVisible(false)
                            self.redLine2:setVisible(false)
                        end
                    else
                        self.zkGemLb2:setVisible(false)
                        self.redLine2:setVisible(false)
                        self.numLb2:setString("10")
                    end
                    if self.parent.initTab2 == true then
                        eventDispatcher:dispatchEvent("cszx.refreshDqjd")
                    end
                    if sData.data.cszx.rewardIndex then
                        if sData.data.cszx.reward then
                            self.cjResult = sData.data.cszx.reward
                        end  
                        local rotates = CCArray:create()
                        for k,v in pairs(sData.data.cszx.rewardIndex) do
                            self.rewardIdx = sData.data.cszx.rewardIndex[#sData.data.cszx.rewardIndex]
                            local rotate = CCRotateTo:create(1,(v-1)*36+1080)
                            rotates:addObject(rotate)
                            local showEff = function()
                                local eff = G_addOneEff(self.bgLayer,poolPosTb[v],20,"ac_cszx_eff",{anchorCcp=ccp(0.5,0.5),startIdx=11,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                eff:setRotation((v-1)*36)
                            end
                            local effFunc = CCCallFunc:create(showEff)
                            rotates:addObject(effFunc)
                            local delay = CCDelayTime:create(0.5)
                            rotates:addObject(delay)
                        end
                        local showFun = function()
                            if sData.data.cszx.reward then
                                FormatItem2(sData.data.cszx.reward,true,true)
                                self.cjResult = nil
                                self.stopBtn:setVisible(false)
                            end  
                        end
                        local call = CCCallFunc:create(showFun)
                        rotates:addObject(call)
                        local seq = CCSequence:create(rotates)

                        self.stopBtn:setVisible(true)
                        self.zz:runAction(seq)

                        G_dadian2("ac_cszx_slc",1)
                    end
                end
            end
            socketHelper:cszx_lottery(type,10,cb)
        end
        if self.cjjNum >= 10 then
            type = 1
            choujiang()
        else
            type = 2
            local params = {}
            params.content = getlocal("ac_cszx_xhzscj",{(vo.openZk and cfg.gemCost10[2] or cfg.gemCost10[1]),10})
            params.name = "ac_cszx_cjts"
            if self:checkNeedPrompt(params.name)==true then
                G_showDailyPromptSmallDialog(self.layerNum+1,params,choujiang)
            else
                choujiang()
            end
        end
    end

    self.dcBtn,self.dcMenu,self.dcLb = G_addBtn(self.bgLayer,self.layerNum,ccp(200,G_SH-986),getlocal("ac_cszx_dc"),"newUI_btn1.png","newUI_btn1.png",danchou,{anchorCcp=ccp(0.5,0.5)})

    self:updateFreeBtn()

    self.slcBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(480,G_SH-986),getlocal("ac_cszx_slc"),"newUI_btn1.png","newUI_btn1.png",slc,{anchorCcp=ccp(0.5,0.5)})
    if G_isIPad(1,2) == 1 then
        self.dcBtn:setPositionY(G_SH-900)
        self.slcBtn:setPositionY(G_SH-900)
    end
end

function acCszxTab1:checkNeedPrompt(name)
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

function acCszxTab1:refreshBaodi()
    local vo = acCszxVoApi:getAcVo()
    self.baodiLb:setString("x"..vo.boxNum)
end

function acCszxTab1:refreshCjj(event,data)
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    local cjj = data.cjj
    self.cjjNumLb:setString(vo.cjj)
    self.cjjNum = vo.cjj
    self.zsPic1:setVisible(self.cjjNum == 0)
    self.cjjPic1:setVisible(self.cjjNum >= 1)
    self.zsPic2:setVisible(self.cjjNum < 10)
    self.cjjPic2:setVisible(self.cjjNum >= 10)

    if self.cjjNum == 0 then
        if self.openZk == true then
            self.numLb1:setString(cfg.gemCost[2])
            self.zkGemLb1:setVisible(true)
            self.redLine1:setVisible(true)
        else
            self.numLb1:setString(cfg.gemCost[1])
            self.zkGemLb1:setVisible(false)
            self.redLine1:setVisible(false)
        end
    else
        self.zkGemLb1:setVisible(false)
        self.redLine1:setVisible(false)
        self.numLb1:setString("1")
    end
    if self.cjjNum < 10 then
        if self.openZk == true then
            self.numLb2:setString(cfg.gemCost10[2])
            self.zkGemLb2:setVisible(true)
            self.redLine2:setVisible(true)
        else
            self.numLb2:setString(cfg.gemCost10[1])
            self.zkGemLb2:setVisible(false)
            self.redLine2:setVisible(false)
        end
    else
        self.zkGemLb2:setVisible(false)
        self.redLine2:setVisible(false)
        self.numLb2:setString("10")
    end
    self:updateFreeBtn()
end

function acCszxTab1:updateFreeBtn()
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    local free = vo.freeNum > 0
    if free then
        self.dcLb:setString(getlocal("ac_cszx_bcmf"))
        self.zsPic1:setVisible(false)
        self.cjjPic1:setVisible(false)
        self.numLb1:setString("")
    else
        self.dcLb:setString(getlocal("ac_cszx_dc"))
        self.zsPic1:setVisible(self.cjjNum == 0)
        self.cjjPic1:setVisible(self.cjjNum >= 1)
        if self.cjjNum == 0 then
            if self.openZk == true then
                self.numLb1:setString(cfg.gemCost[2])
            else
                self.numLb1:setString(cfg.gemCost[1])
            end
        else
            self.numLb1:setString("1")
        end
    end
end

function acCszxTab1:dispose()
    eventDispatcher:removeEventListener("cszx.refreshCjj",self.eventListener)
end