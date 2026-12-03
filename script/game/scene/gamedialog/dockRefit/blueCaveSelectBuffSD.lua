-- 海底蓝洞 选择buff
blueCaveSelectBuffSD=newSmallDialog:new()

function blueCaveSelectBuffSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function blueCaveSelectBuffSD:closeNew()
    if self.parent then
        if self.parent.parent and self.parent.parent.close then
            self.parent.parent:close()
        end
        if self.parent.close then
            self.parent:close()
        end
    end
    self:close()
end

function blueCaveSelectBuffSD:closeNew2()
    if self.closeCallBack then
        self.closeCallBack()
    end
    self:close()
end

function blueCaveSelectBuffSD:initContent()

    if G_isNull(self.closeBtnItem) == false then
        self.closeBtnItem:setPosition(self.dialogWidth - 35,self.dialogHeight - 40)
        -- self.closeBtn:removeFromParentAndCleanup(true)
        -- self.closeBtn = nil
    end

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(self.conW, self.conH))
    layer:setPosition(0,0)
    self.contentBg:addChild(layer, 2)

    local topDescLb = G_addWrapLb(layer, ccp(self.conW/2, self.conH), getlocal("blueCave_selectBuff"), G_getLS(26,22), 500,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1, fColor=G_newGoldColor})

    local selectIdx = 1
    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function setCheckFunc(idx,flag)
            if G_isNull(layer) == false then
                local sp = tolua.cast(layer:getChildByTag(10+idx),"CCSprite")
                if sp then
                    local checkSp = tolua.cast(sp:getChildByTag(5),"CCSprite")
                    if checkSp then
                        checkSp:setVisible(flag)
                    end
                end
            end
        end
        local idx = tag - 100
        if selectIdx ~= idx then
            setCheckFunc(selectIdx,false)
            selectIdx = idx
            setCheckFunc(selectIdx,true)
        end
    end

    local buffData = blueCaveVoApi:getBuffData("bl")
    local list = buffData[#buffData]
    if list then
        local num = #list
        local posXTb = G_getIconSequencePosx(2,160,self.conW/2,num)
        for k, v in pairs(list) do

            local buffIconSp = blueCaveVoApi:getBuffIconSp(v)
            buffIconSp:setPosition(ccp(posXTb[k], G_getPy(topDescLb)-100))
            buffIconSp:setAnchorPoint(ccp(0.5, 0.5))
            layer:addChild(buffIconSp, 1)

            local descLb = G_addWrapLb(layer, ccp(G_getPx(buffIconSp), G_getPy(buffIconSp)-G_getH(buffIconSp)/2-10), blueCaveVoApi:getBuffDescStr(v), G_getLS(20,16), 150,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1})

            local checkBgSp = G_addSp(layer, ccp(G_getPx(buffIconSp),G_getPy(buffIconSp)-180), "newUI_checkBg_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1,tag=10+k})
            local touchSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkBg_1.png", {layerNum=self.layerNum, callFun=clickHandler, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=-1,tag=100+k})
            touchSp:setVisible(false)
            local checkSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkFlag_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=5})
            checkSp:setVisible(k==selectIdx)
        end

        local function changeHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function changeCallBack()
                G_showTipsDialog(getlocal("blueCave_selectBuffPrompt1"))
                self:closeNew2()
            end
            blueCaveVoApi:requestChooseBuff(changeCallBack,selectIdx)
        end
        local changeItem = G_addBtn(layer, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", changeHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
        changeItem:setPosition(self.conW/2, 55)
    end
end