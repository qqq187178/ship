
-- 灭世机甲 显示机甲部位组装小面板
mechaPartComposeSD=newSmallDialog:new()

function mechaPartComposeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function mechaPartComposeSD:dispose()

end

function mechaPartComposeSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end

    if params.mp then
        self.mp = params.mp
    end

    if params.mechaId then
        self.mechaId = params.mechaId
    end

    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    self.titleStr = ""
end

function mechaPartComposeSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.bgLayer:setPositionY(165)
    self.blackTouchCloseBg:setVisible(false)

    self.contentBg:removeFromParentAndCleanup(true)

    self.contentBg = CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    local cfg = mechaVoApi:getCfg("mechaMakeList")[self.mechaId][self.mp]
    local needItem = FormatItem(cfg.make)[1]
    local itemIcon = G_addItem(self.contentBg, self.layerNum, ccp(20,self.dialogHeight/2), 100, needItem, {isShowNum=false,anchorCcp=ccp(0,0.5)})

    local name, desc = mechaVoApi:getPartNameAndDesc(self.mp)
    local nameLb = G_addWrapLb(self.contentBg, ccp(G_getPx(itemIcon)+G_getW(itemIcon)+25, G_getPy(itemIcon)+G_getH(itemIcon)/2+10), name, G_t4, 400,{fColor=G_newGoldColor,anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})
    local lineSp = G_addSp(self.contentBg, ccp(G_getPx(nameLb), G_getPy(nameLb)-G_getH(nameLb)/2-15), "mecha_compose_line.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    local descLb = G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb), G_getPy(lineSp)-G_getH(lineSp)/2-15), desc, G_getLS(20,16), G_getW(nameLb),{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})

    self:showPartIcon()

    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 181 then
        otherGuideMgr:toNextStep()
    end
end

function mechaPartComposeSD:showPartIcon()

    local px, py = self.parent:getPartPos(self.mp)
    local nodePos = self.contentBg:convertToNodeSpace(ccp(px, py))

    local xPosCfg = {
        m1={330,355,480,550,445},
        m2={330,375,460,500,420},
        m3={320,320,450,460,365},
        m4={305,320,410,450,365},
        m5={305,320,410,500,320},
        m6={330,355,480,550,445},
    }
    
    local yPosCfg = {
        m1={5,20,0,0,0},
        m2={30,30,35,0,0},
        m3={45,50,-50,20,0},
        m4={15,0,25,65,0},
        m5={15,0,90,-20,0},
        m6={5,120,0,0,0},
    }
    local pointSp = G_addSp(self.contentBg, ccp(xPosCfg[self.mechaId][self.mp], nodePos.y+yPosCfg[self.mechaId][self.mp]), "mecha_part_point.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
    local lineSp = G_addSp(self.contentBg, ccp(G_getPx(pointSp), G_getPy(pointSp)), "mecha_part_line.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=3})
    local partIconBg = G_addSp(self.contentBg, ccp(G_getPx(lineSp)-G_getW(lineSp)+25, G_getPy(lineSp)+G_getH(lineSp)), "mecha_partIconBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})
    local partIconSp = G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partIcon_"..self.mechaId.."_"..self.mp..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    if self.mechaId=="m6" and self.mp==4 then
        lineSp:setScaleX(-1)
        lineSp:setPositionX(G_getPx(lineSp)-500)
        pointSp:setPositionX(G_getPx(pointSp)-500)
    end

    local ownNum = mechaVoApi:getPartPropNum(self.mechaId,self.mp)
    local cfg = mechaVoApi:getCfg("mechaMakeList")[self.mechaId][self.mp]
    local needItem = FormatItem(cfg.make)[1]
    local partNumBg = G_addSp(partIconBg, ccp(G_getW(partIconBg)/2, 35), "mecha_statusBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local numLb = G_addLb(partIconBg, ccp(G_getPx(partNumBg),G_getPy(partNumBg)), getlocal("ac_redbagback_lb3",{ownNum,needItem.num}), 20, {anchorCcp=ccp(0.5,0.5)})

    if mechaVoApi:checkPartUnlock(self.mechaId, self.mp) == true then
        G_addLb(self.contentBg, ccp(self.dialogWidth/2,-30), getlocal("command_finish_tip"), 26, {fColor=G_ColorEquipGreen,anchorCcp=ccp(0.5,0.5)})
    else
        local btnStr = getlocal("mecha_compose_btn")
        local btnPic = "newUI_btn6.png"
        if ownNum < needItem.num then
            numLb:setColor(G_ColorRedFlower)
            btnStr = getlocal("accessory_get")
            btnPic = "newUI_btn4.png"
        end

        local function operateHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if ownNum < needItem.num then -- 前往获得
                if otherGuideMgr and otherGuideMgr.isGuiding == true then
                    self:closeNew()
                else
                    local pCfg = mechaVoApi:getPropCfg(needItem.key)
                    local wayTb = pCfg.getShow or {}
                    local function closeSelf()
                        self:close()
                    end
                    local params = {needItem=needItem, layerNum=self.layerNum+1, ownNum=ownNum, wayTb=wayTb, callBack=closeSelf}
                    G_showItemGetWaySD(params)
                end
            else
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        G_showTipsDialog(getlocal("alliance_successfulOperation"),28)
                        local cb = self.operateCallBack
                        self:closeNew()
                        if cb then
                            cb()
                        end
                    end
                end
                socketHelper:mechaPartActive(requestCallBack, self.mechaId, self.mp)
            end
        end
        G_addBtn(self.contentBg, self.layerNum, ccp(self.dialogWidth/2, -30), btnStr, btnPic, btnPic, operateHandler, {scale=0.9, fsize=G_getLS(20,16)/0.9, anchorCcp=ccp(0.5,0.5)})
    end

    G_addOneEff(pointSp, getCenterPoint(pointSp), 10, "mecha_part_pointAc", {anchorCcp=ccp(0.5,0.5),isOne=true,delay=0.1,childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(lineSp, ccp(G_getW(lineSp)/2-3,G_getH(lineSp)/2+5), 10, "mecha_part_lineAc", {delayTime1=0.5,anchorCcp=ccp(0.5,0.5),isOne=true,delay=0.1,childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(partIconBg, getCenterPoint(partIconBg), 10, "mecha_part_iconBgAc", {delayTime1=0.5+0.7,anchorCcp=ccp(0.5,0.5),isOne=true,delay=0.1,childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

-- 关闭之前判断是否有回调处理
function newSmallDialog:closeNew()
    if self.closeCallBack then
        self.closeCallBack()
    end
    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 182 then
        otherGuideMgr:toNextStep()
    end
    self:close()
end
