acJzpyDialog = commonDialog:new()

function acJzpyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    G_ap("public/acJzpy/acJzpy")
    return nc;
end

function acJzpyDialog:initTableView()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acJzpyVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.jzpy)
            
            local cfg = acJzpyVoApi:getCfg()
            if cfg.func ~= "minister" then
                self:initTitle()
            else
                local cb = function()
                    self:initTitle()
                end
                heroMinisterVoApi:getInitData(cb)
            end
        end
    end
    socketHelper:jzpy_refresh(callback)
    -- self:initTitle()
end

function acJzpyDialog:initTitle()
    self.panelLineBg:setVisible(false)

    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()
    if cfg.func == "aweapon" then
        G_ap("public/alienWeapon/alienWeaponImage")
    end
    if cfg.func == "minister" then
        G_ap("public/heroMinister")
        G_ap("public/heroMinisterIcon2")
    end

    G_addSp_noPlist(self.bgLayer,acJzpyVoApi:getTopJpg(),ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})
    local BottomBkg = G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-115), 6, acJzpyVoApi:getInfoStrKey(),{anchorCcp=ccp(0.5,0.5)})

    local selectFunc = function()
        if vo and vo.canchange then
            G_showTipsDialog(getlocal("ac_jzpy_ygmwfth"))
        else
            self:showSelect()
        end
    end

    self.targetPos = ccp(G_SW/2-13,G_SH-227)
    local redPos = ccp(205,190)
    if acJzpyVoApi:getCfg().func == "hero" then
        self.targetPos = ccp(G_SW/2+1,G_SH-228)
        redPos = ccp(127,165)
    elseif acJzpyVoApi:getCfg().func == "aitroops" then
        redPos = ccp(276,200)
    elseif acJzpyVoApi:getCfg().func == "adjutant" then
        redPos = ccp(195,205)
    elseif acJzpyVoApi:getCfg().func == "airship" then
        self.targetPos = ccp(G_SW/2+1,G_SH-248)
        redPos = ccp(205,195)
    elseif acJzpyVoApi:getCfg().func == "minister" then
        redPos = ccp(235,195)
    elseif acJzpyVoApi:getCfg().func == "component" then
        self.targetPos = ccp(G_SW/2,G_SH-227)
        redPos = ccp(90,90)
    end
    
    local selectPic = acJzpyVoApi:getSelectPic()
    local selectBtn = G_addBtn(self.bgLayer,self.layerNum,self.targetPos,"",selectPic,selectPic,selectFunc,{touchNum = 4,anchorCcp=ccp(0.5,0.5),childNum=1})
    self.selectBtn = selectBtn

    G_addRedPointSp(self.selectBtn,redPos,1)
    
    self:refreshSelected()

    G_addSp(self.bgLayer,ccp(G_SW/2-13,G_SH-337),"ac_jzpy_wordDi.png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.bgLayer,ccp(G_SW/2-13,G_SH-337),getlocal("ac_jzpy_gmlbhwfgg"),G_getLS(20,16),250,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local tvH = 140
    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLenFun = function()
        if vo and vo.curselect then
            return #cfg.giftList[vo.curselect]
        else
            return cfg.showGiftNums
        end
    end
    local length = cfg.showGiftNums
    if vo and vo.curselect then
        -- length = #cfg.giftList[vo.curselect]
        -- G_dayin(cfg.giftList[vo.curselect])
        -- print(length)
        self:sortTask()
    else
        self:showSelect()
    end
    self.tv = G_addTv(self.bgLayer,ccp(3,15),self.layerNum,CCSizeMake(G_SW-6,G_SH-405),callFunc,callFun2,tvH,length,{anchorCcp=ccp(0,0),getLenFun=getLenFun})
end

function acJzpyDialog:tvHandler(cell,idx,cellH)
    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()
    G_addSp(cell,ccp(G_SW/2,0),"ac_jzpy_cellBg.png",{anchorCcp=ccp(0.5,0)})
    local iconHeight = 60
    if vo and vo.curselect then
        local task = self.sortedList[idx+1]
        local buyLimit = task.buyLimit or 1
        local reward = FormatItem(task.r,nil,true)
        local posXTb = G_getIconSequencePosx(1,iconHeight+8,20,#reward)
        for i=1,#reward,1 do
            G_addItem(cell,self.layerNum,ccp(posXTb[i],45),iconHeight,reward[i],{anchorCcp=ccp(0,0.5),isShowNum=false})
            
            local bgScale = iconHeight/100
            local itemNumBg = G_addSp(cell, ccp(posXTb[i]+iconHeight-2, 45-iconHeight/2+2), "item_numBg.png", {anchorCcp=ccp(1, 0), childNum=2, scale=bgScale, opacity=255})
            itemNumBg:setOpacity(0)
            local numLb=GetTTFLabel("x"..FormatNumber(reward[i].num),20/bgScale)
            numLb:setAnchorPoint(ccp(1, 0.5))
            numLb:setPosition(G_getW(itemNumBg) - 5, G_getH(itemNumBg)/2)
            itemNumBg:addChild(numLb, 1)
        end
        local taskName = getlocal("ac_jzpy_task_"..task.task,{acJzpyVoApi:getSelectName(vo.curselect)})
        local nameLb = G_addWrapLb(cell,ccp(20,112),taskName,G_getLS(20,16),500,{anchorCcp=ccp(0,0.5)})
        local canbuy = false
        local nowLv = acJzpyVoApi:getNowLevel(vo.curselect)
        if nowLv >= task.value then
            nowLv = task.value
            canbuy = true
        end
        local tlb = GetTTFLabel(taskName,G_getLS(20,16),false)
        tlb:setAnchorPoint(ccp(0,0.5))
        tlb:setPosition(ccp(20,112))

        local numLb = G_addLb(cell,ccp(20+tlb:getContentSize().width,112),nowLv.."/"..task.value,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        if canbuy then
            numLb:setColor(G_ColorGreenTask)
        else
            numLb:setColor(G_ColorRed)
        end
        local buyFunc = function()
            if not canbuy then
                G_showTipsDialog(getlocal("ac_jzpy_wmzgmtj"))
            else
                if vo.buyState[task.gid] then
                    if vo.buyState[task.gid][1] > vo.buyState[task.gid][2] then
                        local cb = function(fn,data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true then
                                local acVo = acJzpyVoApi:getAcVo()
                                acVo:updateSpecialData(sData.data.jzpy)
                                if sData.data.jzpy.reward then
                                    FormatItem2(sData.data.jzpy.reward,false,true)
                                end
                                self:sortTask()
                                self.tv:reloadData()
    
                                if acVo and acVo.canchange then
                                    G_removeRedPointSp(self.selectBtn)
                                end
                            end
                        end
                        socketHelper:jzpy_reward(task.gid,cb)
                    elseif vo.buyState[task.gid][2] <= buyLimit then
                        local six=task.price
                        local parStr=(zgmatchCfg.jzpy+six-1).."_"..RemoveFirstChar(task.gid)
                        if G_curPlatName()=="0" then
                            ------- 直购测试接口 --------
                            local function callBack()
                                G_closeAllCommonDialog()
                            end
                            socketHelper:jzpy_testPay(parStr,callBack)
                            ----- 直购测试接口 --------
                        else
                            G_gotoPay(six,parStr,self.layerNum)
                            G_closeAllCommonDialog()
                        end
                    end
                elseif task.price == 0 then
                    local cb1 = function()
                        local cb = function(fn,data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true then
                                local acVo = acJzpyVoApi:getAcVo()
                                acVo:updateSpecialData(sData.data.jzpy)
                                if sData.data.jzpy.reward then
                                    FormatItem2(sData.data.jzpy.reward,false,true)
                                end
                                self:sortTask()
                                self.tv:reloadData()

                                if acVo and acVo.canchange then
                                    G_removeRedPointSp(self.selectBtn)
                                end
                            end
                        end
                        socketHelper:jzpy_reward(task.gid,cb)
                    end
                    local nilFunc = function()
                        
                    end
                    -- G_showSecondConfirm(self.layerNum+1, true,true,getlocal("dialog_title_prompt"),getlocal("ac_jzpy_qrts"),false,cb1,nil,nil,nil,nil,nil,nil,true,true)
                    smallDialog:showSureAndCancle("newUI_bkg2.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cb1,getlocal("dialog_title_prompt"),getlocal("ac_jzpy_qrts"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("ac_ftlb_qrgm_btn"),"")
                elseif task.type == 1 then
                    local six=task.price
                    local parStr=(zgmatchCfg.jzpy+six-1).."_"..RemoveFirstChar(task.gid)
                    if G_curPlatName()=="0" then
                        ------- 直购测试接口 --------
                        local function callBack()
                            G_closeAllCommonDialog()
                        end
                        socketHelper:jzpy_testPay(parStr,callBack)
                        ----- 直购测试接口 --------
                    else
                        G_gotoPay(six,parStr,self.layerNum)
                        G_closeAllCommonDialog()
                    end
                elseif task.type == 2 then
                    local cb = function(fn,data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            local acVo = acJzpyVoApi:getAcVo()
                            acVo:updateSpecialData(sData.data.jzpy)
                            if sData.data.jzpy.reward then
                                FormatItem2(sData.data.jzpy.reward,false,true)
                            end
                            playerVoApi:setGems(playerVoApi:getGems() - task.price)
                            self:sortTask()
                            self.tv:reloadData()

                            if acVo and acVo.canchange then
                                G_removeRedPointSp(self.selectBtn)
                            end
                        end
                    end
                    socketHelper:jzpy_buy(task.gid,cb)
                end
            end
        end
        local btnStr = ""
        local btnImg = "newUI_btn1.png"
        local addZs = false
        local limit = 0
        if vo.buyState[task.gid] then
            local bNum = vo.buyState[task.gid][1]   --购买次数
            local gNum = vo.buyState[task.gid][2]   --领奖次数
            limit = bNum
            if bNum > gNum then
                btnStr = getlocal("daily_scene_get")
                btnImg = "newUI_btn3.png"
            elseif task.price == 0 or bNum >= buyLimit then
                btnStr = getlocal("activity_hadReward")
            elseif bNum <= buyLimit then
                local moneyNum,mType = G_getMoneyName(task.price)
                btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
                btnImg = "newUI_btn2.png"
            end
        else
            if task.price == 0 then
                btnStr = getlocal("daily_lotto_tip_2")
            elseif task.type == 1 then
                local moneyNum,mType = G_getMoneyName(task.price)
                btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
                btnImg = "newUI_btn2.png"
            elseif task.type == 2 then
                btnStr = ""..task.price
                addZs = true
                btnImg = "newUI_btn2.png"
            end
        end
        if task.price ~= 0 then
            local limitLb = G_addWrapLb(cell,ccp(G_SW - 40,112),getlocal("ac_jzpy_task_limit",{limit,buyLimit}),G_getLS(20,16),100,{anchorCcp=ccp(1,0.5)})
        end
        
        if task.type == 1 and task.price > 0 then
            G_addSp(cell, ccp(490,75), "vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
            G_addLb(cell, ccp(530,75), task.vipPoint or "",18,{anchorCcp=ccp(0,0.5)})
        end
        local buyBtn = G_addBtn(cell,self.layerNum,ccp(530,30),btnStr,btnImg,btnImg,buyFunc,{anchorCcp=ccp(0.5,0.5)})
        if addZs then
            G_addSp(cell,ccp(490,30),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
        end
        if vo.buyState[task.gid] then
            local bNum = vo.buyState[task.gid][1]   --购买次数
            local gNum = vo.buyState[task.gid][2]   --领奖次数
            if bNum > gNum then
                G_addRedPointSp(buyBtn,ccp(140,50),1)
            elseif  gNum >= buyLimit then
                buyBtn:setEnabled(false)
            end
        end

        local gotoFunc = function()
            acJzpyVoApi:gotoHandler(self.layerNum)
            self:close()
        end
        G_addBtn(cell,self.layerNum,ccp(610,112),"","ac_jzpy_jt.png","ac_jzpy_jt.png",gotoFunc,{anchorCcp=ccp(0.5,0.5)})
    else
        local taskName = acJzpyVoApi:getDescStr()
        local nameLb = G_addWrapLb(cell,ccp(20,115),taskName,G_getLS(20,16),500,{anchorCcp=ccp(0,0.5)})
        local posXTb = G_getIconSequencePosx(1,iconHeight+8,20,4)
        for i=1,4,1 do
            G_addSp(cell,ccp(posXTb[i],45),"ac_jzpy_wenhao.png",{scale=0.83,anchorCcp=ccp(0,0.5)})
        end
        G_addWrapLb(cell,ccp(G_SW-50,60),getlocal("backstage12013"),G_getLS(20,16),120,{anchorCcp=ccp(1,0.5),lbType="right"})
    end
end

function acJzpyDialog:refreshSelected()
    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()
    if self.selected ~= nil then
        self.selected:removeFromParentAndCleanup(true)
    end
    if vo and vo.curselect then
        self.selectBtn:getChildByTag(30303):setVisible(false)
        if cfg.func == "aweapon" then
            self.selected = alienWeaponVoApi:getWeaponIcon(vo.curselect,function()end,nil,nil,true)
            self.selected:setPosition(G_SW/2-13,G_SH-226)
            self.selected:setScale(0.63)
        elseif cfg.func == "badge" then
            local medalVo = acJzpyVoApi:getFirstMedalsByType(vo.curselect)
            self.selected = medalVoApi:getMedalIcon(medalVo.id,function()end,nil,true,true)
            self.selected:setPosition(G_SW/2-12.5,G_SH-213)
            self.selected:setScale(1.18)
        elseif cfg.func == "hero" then
            local funcVo = acJzpyVoApi:getFuncVo({aid=vo.curselect})
            self.selected = heroVoApi:getHeroIcon2(funcVo.hid,funcVo.productOrder,self.bgLayer)
            self.selected:setPosition(self.targetPos)
            self.selected:setScale(0.8)
        elseif cfg.func == "adjutant" then
            local adjInfo = acJzpyVoApi:getFuncVo({aid=vo.curselect})
            local equipFlag, adjInfo, maxLv= heroAdjutantVoApi:getAdjMaxLv(vo.curselect)
            self.selected = heroAdjutantVoApi:getAdjutantIcon(adjInfo[3], nil, true, function()end, nil, nil, maxLv)
            self.selected:setPosition(self.targetPos)
            self.selected:setScale(0.45)
        elseif cfg.func == "aitroops" then
            local adjInfo = acJzpyVoApi:getFuncVo({aid=vo.curselect})
            self.selected = aiTroopsVoApi:getTroopsIconNew(adjInfo.aid, function()end)
            self.selected:setPosition(ccp(self.targetPos.x - 2, self.targetPos.y))
            self.selected:setScale(0.6)
        elseif cfg.func == "airship" then
            local name,pic,desc,id,index,eType,equipId,iconbg,mpic = getItem(vo.curselect,"airs",1)
            self.selected = G_getItemIcon({name=name,pic=pic,desc=desc,id=id,index=index,eType=eType,equipId=equipId,iconbg=iconbg,mpic=mpic},118,false,self.layerNum)
            self.selected:setPosition(G_SW/2,G_SH-230)
        elseif cfg.func == "minister" then
            local vo1 = heroMinisterVoApi:getMinisterVoByMid(vo.curselect)
            if vo1 == nil then
                vo1 = heroMinisterVo:new()
                vo1:initVo(vo.curselect,{},{})
            end
            self.selected = heroMinisterVoApi:getCard(self.bgLayer,ccp(G_SW/2,G_SH-230),vo1,self.layerNum,nil,nil,false,true)
            self.selected:setAnchorPoint(ccp(0.5,0.5))
            self.selected:setPosition(G_SW/2,G_SH-230)
        elseif cfg.func == "component" then
            local function iconTouch(p1,p2,tag)

            end
            self.selected = tacticalVoApi:getChipIconById(vo.curselect,1,iconTouch,-(self.layerNum-1)*20-3)
            self.selected:setAnchorPoint(ccp(0.5,0.5))
            self.selected:setPosition(ccp(G_SW/2,G_SH-227))
        end
        if cfg.func ~= "hero" and cfg.func ~= "minister" then
            self.bgLayer:addChild(self.selected,2)
        end

        if vo and vo.canchange then
            G_removeRedPointSp(self.selectBtn)
        end
    end
    local length = cfg.showGiftNums
    if vo and vo.curselect then
        length = #cfg.giftList[vo.curselect]
        self:sortTask()
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function acJzpyDialog:sortTask()
    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()
    self.sortedList = cfg.giftList[vo.curselect]
    local sortFunc = function(a,b)
        a.state = 4
        b.state = 4
        if a.price == 0 then
            a.state = 0
        end
        if b.price == 0 then
            b.state = 0
        end
        if vo.buyState then
            if vo.buyState[a.gid] then
                if vo.buyState[a.gid][1] > vo.buyState[a.gid][2] then
                    a.state = 1
                elseif vo.buyState[a.gid][2] == vo.buyState[a.gid][1] then
                    a.state = 3
                else
                    a.state = 2
                end
            end
            if vo.buyState[b.gid] then
                if vo.buyState[b.gid][1] > vo.buyState[b.gid][2] then
                    b.state = 1
                elseif  vo.buyState[b.gid][2] == vo.buyState[b.gid][1] then
                    b.state = 3
                else
                    b.state = 2
                end
            end
        end
        if a.state ~= b.state then
            return a.state<b.state
        else
            return a.index<b.index   
        end
    end
    table.sort(self.sortedList,sortFunc)
end

function acJzpyDialog:showSelect()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJzpySelectDialog"
    local openDialog=acJzpySelectDialog:new()
    local sd = openDialog:init(self.layerNum+1, CCSizeMake(560, 720),self)
    sceneGame:addChild(sd,self.layerNum+1)  
end

function acJzpyDialog:dispose()
    self.layerNum = nil
    self.bgLayer = nil
    G_rp("public/acJzpy/acJzpy")
    G_rj(acJzpyVoApi:getTopJpg())

    local cfg = acJzpyVoApi:getCfg()
    if cfg.func == "aweapon" then
        G_rp("public/alienWeapon/alienWeaponImage")
    end

    if cfg.func == "minister" then
        G_rp("public/heroMinister")
        G_rp("public/heroMinisterIcon2")
    end
end