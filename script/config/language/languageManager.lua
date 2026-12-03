languageManager={}
wzCfg={}

function languageManager:init()
    local str= CCUserDefault:sharedUserDefault():getStringForKey(G_local_curLanguage)
    if str=="" then
        local tmpLanCfg=platCfg.platCfgDefaultLan[G_curPlatName()]
        if tmpLanCfg~=nil then
              str=tmpLanCfg
        else
              str=G_getOSCurrentLanguage() --获取设备当前选择的语言
        end
        if platCfg.platCfgDeviceLangToGameLang[str]~=nil then
             str=platCfg.platCfgDeviceLangToGameLang[str]
        end
        if platCfg.platCfgLanType[G_curPlatName()]~=nil then

             local allLang=platCfg.platCfgLanType[G_curPlatName()]
             if type(allLang)==type(table) then
                    local hasLang=false
                    for k,v in pairs(allLang) do
                        if k==str then
                            hasLang=true
                        end
                    end
                    if hasLang==false then
                        str="en"
                    end
             else
                    if str~=allLang then
                         str="en"
                    end
             end
        end
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_curLanguage,str)    
    end
    if  platCfg.platCfgSetSDKUserLanguage[G_curPlatName()]~=nil then
    
        local  cvrtTb=platCfg.platCfgDeviceLangToGameLang
        local  curDeviceLang=str
        for k,v in pairs(cvrtTb) do
             if v==str then
                  curDeviceLang=k
             end
        end
        local tmpTb={}
        tmpTb["action"]="setLanguage"
        tmpTb["parms"]={}
        tmpTb["parms"]["language"]=curDeviceLang
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    if str=="en" and platCfg.platCfgChoseEn[G_curPlatName()]~=nil then
        str=platCfg.platCfgChoseEn[G_curPlatName()]
    end
    G_CurLanguageName=str

    if G_is3KwanPlat2() and str=="cn" then
        str="sh"
    end

    require ("luascript/script/config/language/"..str)
    require ("luascript/script/config/language/"..str.."2")
    require ("luascript/script/config/language/"..str.."3")
    require ("luascript/script/config/language/"..str.."4")
    require ("luascript/script/config/language/"..str.."5")
    require ("luascript/script/config/language/"..str.."6")
    require "luascript/script/config/gameconfig/platFormCfg"
    require "luascript/script/config/gameconfig/colorCfg"
    platFormCfg:changePlatCfg()
end

function getlocal(key,value,subValue)
    if G_getBHVersion()==2 then
        require ("luascript/script/config/language/cn_test")
    end
    if base.harmonyversion==1 then
        require ("luascript/script/config/language/cn_shenHe")
    end
    local wz
    if base.harmonyversion==1 then
        if wzCfg[G_getCurChoseLanguage().."shenhe"]~=nil then
            wz=wzCfg[G_getCurChoseLanguage().."shenhe"][key]
        end
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."test"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."test"][key]
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."2"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."2"][key]
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."3"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."3"][key]
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."4"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."4"][key]
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."5"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."5"][key]
    end
    if wz==nil and wzCfg[G_getCurChoseLanguage().."6"]~=nil then
        wz=wzCfg[G_getCurChoseLanguage().."6"][key]
    end
    if wz==nil then
        local ishavekey=false
        if wzCfg[G_getCurChoseLanguage()]~=nil then
            wz=wzCfg[G_getCurChoseLanguage()][key]
            if wz~=nil then
                 ishavekey=true
            end
        end
        if ishavekey==false then

            if platFormCfg[key]==nil then
                do
                    return key
                end
            else
                do
                    return platFormCfg[key]
                end
            end
        end
    end
    if value and type(value)=="table" then
        for k,v in pairs(value) do
            wz = string.gsub(wz,"%%s",v,1)
            wz = string.gsub(wz,"{"..k.."}",v)
        end
    end
	while string.find(wz,"#(.-)#")~=nil do
		local startIdx,endIdx=string.find(wz,"#(.-)#")
		
		local firstStr=""
		local endStr=""
		if startIdx>1 then
			firstStr=string.sub(wz,1,startIdx-1)
		end
		if endIdx<string.len(wz) then
			endStr=string.sub(wz,endIdx+1)
		end
		if endIdx-startIdx>1 then
            local newKey=string.sub(wz,startIdx+1,endIdx-1)
            wz=firstStr..getlocal(newKey,subValue)..endStr
		else
			wz=firstStr..endStr
		end
	end

    if G_getBHVersion()==2 then
        if string.find(wz,"统率书")~=nil then
            wz=G_stringGsub(wz,"统率书","声望书")
        end
        if string.find(wz,"热核炸药")~=nil then
            wz=G_stringGsub(wz,"热核炸药","热能弹")
        end

        if string.find(wz,"迁徙令")~=nil then
            wz=G_stringGsub(wz,"迁徙令","寻矿指南")
        end

        if string.find(wz,"高级寻矿指南")~=nil then
            wz=G_stringGsub(wz,"高级寻矿指南","高级迁徙令")
        end

        --迁徙令的描述
        if key == "sample_prop_des_1005" then
            wz = "前往世界地图上某个位置寻找稀土资源，使用后可获得10k稀土。"
        end
        --迁徙令使用之前的描述
        if key == "randomMoveIsland" then
            wz = "您在一个未知坐标寻找到10k稀土资源，确认前往吗？"
        end

        if key=="sample_prop_des_2022" then
            wz="使用后可获得1点声望值，并额外赠送声望或提升统率等级"
        end
        if key=="sample_prop_des_5015" then
            wz="珍贵的硬币，大家通常使用它兑换资源矿产！"
        end
        if key=="sample_prop_des_2021" then
            wz="提升指挥官技能等级，可以关卡，每日任务和资源兑换中获得"
        end

        if key == "daily_task_name_404" then
            wz = "兑换高级资源2次"
        end
    end
    
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil then 

        if string.find(wz,"VIP10")~=nil then
            wz=G_stringGsub(wz,"VIP10",platCfg.platCfgShowVipText[G_curPlatName()]["VIP10"])
        
        elseif string.find(wz,"VIP")~=nil then
            local a,b=string.find(wz,"VIP")
            local c=G_stringGetAt(wz,b+1,b+1)
            if tonumber(c)~=nil then
                if platCfg.platCfgShowVipText[G_curPlatName()]~=nil then
                    local hhh="VIP"..c
                    wz=G_stringGsub(wz,"VIP"..c,platCfg.platCfgShowVipText[G_curPlatName()]["VIP"..c])
                end
            else
                wz=G_stringGsub(wz,"VIP","Medal")
            end
        end
        for i=1,3 do
            if string.find(wz,"VIP10")~=nil then
                wz=G_stringGsub(wz,"VIP10",platCfg.platCfgShowVipText[G_curPlatName()]["VIP10"])
        
            elseif string.find(wz,"VIP")~=nil then
                local a,b=string.find(wz,"VIP")
                local c=G_stringGetAt(wz,b+1,b+1)
                if tonumber(c)~=nil then
                    if platCfg.platCfgShowVipText[G_curPlatName()]~=nil then
                        local hhh="VIP"..c
                        wz=G_stringGsub(wz,"VIP"..c,platCfg.platCfgShowVipText[G_curPlatName()]["VIP"..c])
                    end
                else
                    wz=G_stringGsub(wz,"VIP","Medal")
                end
            else
                break
            end 
        end


        
        if string.find(wz,"vip")~=nil then
            wz=G_stringGsub(wz,"vip","Medal")
        end
    
    end
	
    return wz
end
function getBMFntSrc()
    if G_country=="cn" then
        return "zh-Hans.fnt"
    end
end

function getNewCn( ... )
    require ("luascript/script/config/language/cn")
    require ("luascript/script/config/language/cn2")
    require ("luascript/script/config/language/cn3")

    local function translate()
        local path = "/Users/mali/Documents/ship/projects/Tank/Resources/luascript/script/config/language/cn11.lua"
        local path2 = "/Users/mali/Documents/ship/projects/Tank/Resources/luascript/script/config/language/cn12.lua"
        local path3 = "/Users/mali/Documents/ship/projects/Tank/Resources/luascript/script/config/language/cn13.lua"
        local f = assert(io.open(path, "w"))
        local f2 = assert(io.open(path2, "w"))
        local f3 = assert(io.open(path3, "w"))

        for k,v in pairs(wzCfg["cn"]) do
            wzCfg["cn"][k] = string.gsub(v, "\n", "|***|")--替换 \n
        end
        for k2,v2 in pairs(wzCfg["cn2"]) do
            wzCfg["cn2"][k2] = string.gsub(v2, "\n", "|***|")--替换 \n
        end
         for k3,v3 in pairs(wzCfg["cn3"]) do
            wzCfg["cn3"][k3] = string.gsub(v3, "\n", "|***|")--替换 \n
        end

        local str = 'wzCfg["cn"]=\n{\n'
        local str2 = 'wzCfg["cn2"]=\n{\n'
        local str3 = 'wzCfg["cn3"]=\n{\n'
        f:write(str)--开头
        f2:write(str2)--开头
        f3:write(str3)--开头

        for k,v in pairs(wzCfg["cn"]) do
            local str = k.."=".."\""..getlocal(k).."\""..",".."\n"
            str = string.gsub(str, "|***|", "\\n")--替换 \n
            f:write(str)
        end

        for k2,v2 in pairs(wzCfg["cn2"]) do
            local str2 = k2.."=".."\""..getlocal(k2).."\""..",".."\n"
            str2 = string.gsub(str2, "|***|", "\\n")--替换 \n
            f2:write(str2)
        end

        for k3,v3 in pairs(wzCfg["cn3"]) do
            local str3 = k3.."=".."\""..getlocal(k3).."\""..",".."\n"
            str3 = string.gsub(str3, "|***|", "\\n")--替换 \n
            f3:write(str3)
        end

        f:write("}")--结尾
        f:close();
        f2:write("}")--结尾
        f2:close();
        f3:write("}")--结尾
        f3:close();
    end

    translate()
end


-- function getNewCn( ... )
--     require ("luascript/script/config/language/cn")
--     require ("luascript/script/config/language/cn2")
--     local function write_content(fileName,content )
--         local f = assert(io.open(fileName, 'a'))
--         f:write(content)

--         f:close()
--     end

--     for k,v in pairs(wzCfg["cn"]) do
--         local str = k.."=".."\""..getlocal(k).."\""..",".."\n"
--         write_content("/Users/maliquan/Documents/ship/projects/Tank/Resources/luascript/script/config/language/cn3.lua",str)
--     end

--     for k,v in pairs(wzCfg["cn2"]) do
--         local str = k.."=".."\""..getlocal(k).."\""..",".."\n"
--         write_content("/Users/maliquan/Documents/ship/projects/Tank/Resources/luascript/script/config/language/cn4.lua",str)

--     end
-- end



