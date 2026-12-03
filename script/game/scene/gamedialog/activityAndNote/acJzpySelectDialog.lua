acJzpySelectDialog = smallDialog:new()

function acJzpySelectDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJzpySelectDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("ac_jzpy_select"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    G_addScale9Sp(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-80),"grayAlphaCommonBG.png",CCRect(10,10,1,1),CCSizeMake(self.bgSize.width-20,50),{anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-80),acJzpyVoApi:getDescStr(),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local tvH = 190
    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.curSelect = 0
    if vo and vo.curselect then
        self.curSelect = vo.curselect
    end

    self.sortedList = acJzpyVoApi:getCanSelectList()

    if cfg.func == "badge" then
        tvH = 130
    end

    self.tvNum = #self.sortedList
    self.tv = G_addTv(dialogBg,ccp(25,100),self.layerNum,CCSizeMake(self.bgSize.width-50,self.bgSize.height-220),callFunc,callFun2,tvH,math.ceil(self.tvNum/cfg.showNums),{anchorCcp=ccp(0,0)})

    local qdcb = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local acVo = acJzpyVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.jzpy)
                self.acDialog:refreshSelected()
                G_showTipsDialog(getlocal("ac_jzpy_selectSucceed"))
                self:close()
            end
        end
        socketHelper:jzpy_choose(self.curSelect,cb)
    end
    self.selTipLb = G_addWrapLb(self.bgLayer,ccp(self.bgSize.width/2,80),getlocal("ac_jzpy_qxxzpymb"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    self.qdBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.bgSize.width/2,42),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",qdcb,{anchorCcp=ccp(0.5,0.5)})
    if self.curSelect == 0 then
        self.qdBtn:setEnabled(false)
        self.selTipLb:setVisible(true)
    else
        self.selTipLb:setVisible(false)
        self.qdBtn:setEnabled(true)
    end
    return self.dialogLayer
end

function acJzpySelectDialog:getClickVo(tag)
    if self.sortedList[tag] then
        return acJzpyVoApi:getFuncVo(self.sortedList[tag])
    end
end

function acJzpySelectDialog:tvHandler(cell,idx,cellH)
    local vo = acJzpyVoApi:getAcVo()
    local cfg = acJzpyVoApi:getCfg()

    local clickHandler = function(tag)
        local funcVo = self:getClickVo(tag)
        if funcVo == nil then
            local tipsStr = getlocal("ac_jzpy_wyywfxz")
            if cfg.func == "adjutant" then
                tipsStr = getlocal("ac_jzpy_tipsNotEquip")
            end
            G_showTipsDialog(tipsStr)
            do return end
        end
        self.curSelect = self.sortedList[tag].aid
        local point = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(point)
        self.selTipLb:setVisible(false)
        self.qdBtn:setEnabled(true)
    end
    for i=1,cfg.showNums,1 do
        local cellIdx = idx*cfg.showNums+i
        if cellIdx > self.tvNum then
            do return cell end
        end
        local funcVo = self:getClickVo(cellIdx)
        local iconSp = nil
        if cfg.func == "aweapon" then
            if funcVo == nil then
                iconSp = alienWeaponVoApi:getWeaponIcon(self.sortedList[cellIdx].aid,clickHandler,true,nil,nil)
            else
                iconSp = alienWeaponVoApi:getWeaponIcon(self.sortedList[cellIdx].aid,clickHandler,nil,nil,true)
            end
        elseif cfg.func == "badge" then
            if self.sortedList[cellIdx].id then
                iconSp = medalVoApi:getMedalIcon(self.sortedList[cellIdx].id,clickHandler,nil,true,true)
            else
                iconSp = medalVoApi:getMedalCfgIcon(self.sortedList[cellIdx].aid,clickHandler,nil,true)
            end
        elseif cfg.func == "hero" then
            local function shabiHandler(p1,p2,tag)
                clickHandler(tag)
            end
            if funcVo == nil then
                local hid = self.sortedList[cellIdx].aid
                iconSp = heroVoApi:getHeroIcon2(hid,heroVoApi:getHeroCfgQuality(hid),cell)
            else
                iconSp = heroVoApi:getHeroIcon2(funcVo.hid,funcVo.productOrder,cell)
            end
            local touchSp = LuaCCSprite:createWithSpriteFrameName("troops_heroBkg1.png",shabiHandler)
            touchSp:setPosition((i*2-1)*(self.bgSize.width-50)/(cfg.showNums*2),cellH/2)
            touchSp:setAnchorPoint(ccp(0.5,0.5))
            touchSp:setScale(0.8)
            touchSp:setTag(cellIdx)
            touchSp:setTouchPriority(-(self.layerNum-1)*20-2)
            touchSp:setVisible(false)
            cell:addChild(touchSp,3)
        elseif cfg.func == "adjutant" then
            local function iconTouch(p1,p2,tag)
                clickHandler(tag)
            end
            local equipFlag, adjInfo, showLv = heroAdjutantVoApi:getAdjMaxLv(self.sortedList[cellIdx].aid)
            iconSp = heroAdjutantVoApi:getAdjutantIcon(self.sortedList[cellIdx].aid, nil, true, iconTouch, nil, nil, showLv)
        elseif cfg.func == "aitroops" then
            local function iconTouch(p1,p2,tag)
                clickHandler(tag)
            end
            iconSp = aiTroopsVoApi:getTroopsIconNew(self.sortedList[cellIdx].aid, iconTouch)
        elseif cfg.func == "airship" then
            local name,pic,desc,id,index,eType,equipId,iconbg,mpic = getItem(self.sortedList[cellIdx].aid,"airs",1)
            local item = {name=name,pic=pic,desc=desc,id=id,index=index,eType=eType,equipId=equipId,iconbg=iconbg,mpic=mpic}
            local showDialog = function()
                require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipHXLvPanel"
                local td=warAirShipHXLvPanel:new()
                td:init(self.layerNum+1, "s"..string.sub(self.sortedList[cellIdx].aid,2), nil, nil, "sure")
            end
            iconSp = G_getItemIcon(item,150,false,self.layerNum,showDialog)
            local lvBkg=G_addScale9Sp(iconSp, ccp(G_getW(iconSp),0), "ac_common_bkg.png", CCRect(1, 1, 1, 1), CCSizeMake(60,25), {anchorCcp=ccp(1,0), opacity=180} )
            local lvNum=warAirShipVoApi:getWeaponsLvById("s"..string.sub(self.sortedList[cellIdx].aid,2))
            G_addLb(lvBkg, G_getC(lvBkg), G_LV()..lvNum, 18, {anchorCcp=ccp(0.5,0.5)})
        elseif cfg.func == "minister" then
            local function iconTouch(p1,p2,tag)
                clickHandler(tag)
            end
            local vo1 = heroMinisterVoApi:getMinisterVoByMid(self.sortedList[cellIdx].aid)
            if vo1 == nil then
                vo1 = heroMinisterVo:new()
                vo1:initVo(self.sortedList[cellIdx].aid,{},{})
            end
            iconSp = heroMinisterVoApi:getCard(cell,ccp((i*2-1)*(self.bgSize.width-50)/(cfg.showNums*2),cellH/2),vo1,self.layerNum,iconTouch,cellIdx,false,true)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            -- iconSp = aiTroopsVoApi:getTroopsIconNew(self.sortedList[cellIdx].aid, iconTouch)
        elseif cfg.func == "component" then
            -- local function iconTouch(p1,p2,tag)
            --     clickHandler(tag)
            -- end
            iconSp = tacticalVoApi:getChipIconById(self.sortedList[cellIdx].aid,1,nil,-(self.layerNum-1)*20-3)
            iconSp:setTag(cellIdx)
            local lbName = tacticalVoApi:getChipNameById(self.sortedList[cellIdx].aid)
            G_addLb(iconSp,ccp(G_getW(iconSp) / 2 - 10,G_getPy(iconSp) - 25),lbName,G_getLS(18,15),{anchorCcp = ccp(0.5,0.5)})
        end
        iconSp:setPosition((i*2-1)*(self.bgSize.width-50)/(cfg.showNums*2),cellH/2)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setTag(cellIdx)
        local iconScale = 0.8
        if cfg.func == "adjutant" then
            iconScale = 0.52
        end
        if cfg.func == "airship" then
            iconScale = 1
        end
        iconSp:setScale(iconScale)

        if cfg.func ~= "hero" and cfg.func ~= "minister" then
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp,2)
        end

        -- 该徽章暂未拥有
        if cfg.func == "badge" then
            local iconBgSp = CCSprite:createWithSpriteFrameName("medal_pos_box.png")
            iconBgSp:setScale(0.8)
            iconBgSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
            cell:addChild(iconBgSp,1)

            local lvLb = tolua.cast(iconSp:getChildByTag(1),"CCLabelTTF")
            if lvLb then
                lvLb:setAnchorPoint(ccp(0.5,1))
                lvLb:setPositionY(-8)
                lvLb:setScale(1/iconSp:getScale())
            end
        end

        if cfg.func == "badge" or cfg.func == "hero" or cfg.func == "adjutant" or cfg.func == "aitroops" or cfg.func == "airship" or cfg.func == "minister" or cfg.func == "component" then
            local showFlag = false
            if cfg.func == "badge" and self.sortedList[cellIdx].id == nil then
                showFlag = true
            end
            if cfg.func == "hero" and heroVoApi:isExistHero({hid=self.sortedList[cellIdx].aid}) == false then
                showFlag = true
            end
            if cfg.func == "adjutant" then
                local equipFlag = heroAdjutantVoApi:getAdjMaxLv(self.sortedList[cellIdx].aid)
                if equipFlag == false then
                    showFlag = true
                end
            end
            if cfg.func == "aitroops" then
                local isOwn = aiTroopsVoApi:checkHasOwnAI(self.sortedList[cellIdx].aid)
                if isOwn == false then
                    showFlag = true
                end
            end
            if cfg.func == "airship" then
                local isOwn = warAirShipVoApi:getNumByPid(self.sortedList[cellIdx].aid) > 0
                if isOwn == false then
                    showFlag = true
                end
            end
            if cfg.func == "minister" then
                local isOwn = heroMinisterVoApi:getMinisterVoByMid(self.sortedList[cellIdx].aid).isHave
                if isOwn == false then
                    showFlag = true
                end
            end
            if cfg.func == "component" then
                local isOwn = tacticalVoApi:getTacticalIsAssembleById(self.sortedList[cellIdx].aid)
                if not isOwn then
                    showFlag = true
                end
            end

            if showFlag then
                local blackSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
                blackSp:setContentSize(CCSizeMake(iconSp:getContentSize().width*iconSp:getScale(),iconSp:getContentSize().height*iconSp:getScale()))
                blackSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                cell:addChild(blackSp,4)

                local lbStr = getlocal("inownStr")
                if cfg.func == "adjutant" then
                    lbStr = getlocal("skill_equip_empty2")
                end
                G_addWrapLb(blackSp,ccp(blackSp:getContentSize().width/2,blackSp:getContentSize().height/2),lbStr,G_getLS(20,16),blackSp:getContentSize().width-5,{fColor=G_ColorRed,anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
            end
        end


        
        local posX,posY = (self.bgSize.width-50)/cfg.showNums*i-25,30
        if cfg.func=="badge" then
            posX = iconSp:getPositionX()+iconSp:getContentSize().width/2*iconSp:getScale()-10
            posY = iconSp:getPositionY()-iconSp:getContentSize().height/2*iconSp:getScale()+10
        elseif cfg.func=="hero" then
            posX = posX - 7
            posY = posY - 9
        end
        G_addBtn(cell,self.layerNum,ccp(posX,posY),"","ac_jzpy_check.png","ac_jzpy_check.png",clickHandler,{tag=cellIdx,childNum=3,anchorCcp=ccp(0.5,0.5)})
    
        if self.curSelect == self.sortedList[cellIdx].aid then
            G_addSp(cell,ccp(posX,posY),"ac_jzpy_checked.png",{childNum=3,anchorCcp=ccp(0.5,0.5)})
        end
    end
end