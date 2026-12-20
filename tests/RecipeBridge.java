import java.lang.reflect.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import se.krka.kahlua.vm.*;
import se.krka.kahlua.j2se.J2SEPlatform;
import se.krka.kahlua.luaj.compiler.LuaCompiler;
import se.krka.kahlua.converter.KahluaConverterManager;
import se.krka.kahlua.integration.expose.LuaJavaClassExposer;
import zombie.Lua.KahluaNumberConverter;

/** Native parsers and option readers only. Never creates a world or game state. */
public final class RecipeBridge {
    static int checks;
    static void check(boolean value,String label) { checks++;if(!value)throw new AssertionError(label); }
    static Field field(Class<?> type,String name)throws Exception{
        for(Class<?> c=type;c!=null;c=c.getSuperclass())try{Field f=c.getDeclaredField(name);f.setAccessible(true);return f;}catch(NoSuchFieldException ignored){}
        throw new NoSuchFieldException(name);
    }
    static Object parse(Path path)throws Exception{
        Class<?> parser=Class.forName("zombie.scripting.ScriptParser");
        String text=new String(Files.readAllBytes(path),StandardCharsets.UTF_8);
        text=(String)parser.getMethod("stripComments",String.class).invoke(null,text);
        return parser.getMethod("parse",String.class).invoke(null,text);
    }
    static Object first(Object block)throws Exception{return ((List<?>)block.getClass().getField("children").get(block)).get(0);}
    static String value(Object block,String name)throws Exception{
        Object v=block.getClass().getMethod("getValue",String.class).invoke(block,name);
        return v==null?null:v.getClass().getMethod("getValue").invoke(v).toString().trim();
    }
    public static void main(String[]args)throws Exception{
        Path main=Paths.get(args[0]);
        Class<?> manager=Class.forName("zombie.scripting.ScriptManager");
        field(manager,"currentLoadFileMod").set(null,"SuQingFreshnessLunchbox");
        field(manager,"currentLoadFileAbsPath").set(null,main.resolve("media/scripts/items_FreshnessLunchbox.txt").toString());
        field(manager,"currentLoadFileName").set(null,"items_FreshnessLunchbox.txt");
        Object root=parse(main.resolve("media/scripts/recipes_FreshnessLunchbox.txt"));
        Class<?> block=root.getClass();
        Class<?> moduleClass=Class.forName("zombie.scripting.objects.ScriptModule");
        Object module=moduleClass.getConstructor().newInstance();moduleClass.getField("name").set(module,"SuQingFreshnessLunchbox");
        Object recipesModule=first(parse(main.resolve("media/scripts/recipes_FreshnessLunchbox.txt")));
        List<?> recipeBlocks=(List<?>)block.getField("children").get(recipesModule);
        check(recipeBlocks.size()==2,"two independent native crafting routes");
        Class<?> recipeClass=Class.forName("zombie.scripting.entity.components.crafting.CraftRecipe");
        Class<?> inputClass=Class.forName("zombie.scripting.entity.components.crafting.InputScript");
        J2SEPlatform platform=new J2SEPlatform();
        KahluaTable env=platform.newEnvironment();
        KahluaThread thread=new KahluaThread(platform,env);
        thread.debugOwnerThread=Thread.currentThread();
        KahluaConverterManager conv=new KahluaConverterManager();
        KahluaNumberConverter.install(conv);
        Set<Class<?>> allowed=Set.of(ArrayList.class,AbstractList.class,List.class,AbstractCollection.class,Collection.class,Object.class,recipeClass,inputClass,recipeClass.getSuperclass(),Class.forName("zombie.scripting.entity.components.crafting.CraftRecipe$IOScript"));
        LuaJavaClassExposer exp=new LuaJavaClassExposer(conv,platform,env,env){
            @Override public boolean shouldExpose(Class<?> t){return t!=null && allowed.contains(t);}
        };
        for(Class<?> type:List.of(ArrayList.class,recipeClass,inputClass)) exp.exposeLikeJava(type);
        KahluaTable table=platform.newTable();
        env.rawset("registered",table);
        for(int route=0;route<2;route++){
        Object recipeBlock=recipeBlocks.get(route);
        String name=route==0?"MakeFreshnessLunchboxFromLunchbox":"MakeFreshnessLunchboxFromMetal";
        Object recipe=recipeClass.getConstructor().newInstance();recipeClass.getMethod("setModule",moduleClass).invoke(recipe,module);
        check(name.equals(block.getField("id").get(recipeBlock)),"stable route ID "+route);
        field(recipeClass,"scriptObjectName").set(recipe,name);
        recipeClass.getMethod("Load",String.class,block).invoke(recipe,name,recipeBlock);
        table.rawset("SuQingFreshnessLunchbox."+name,recipe);
        List<?> inputs=(List<?>)recipeClass.getMethod("getInputs").invoke(recipe);
        check(inputs.size()==6,"source or metal, digital, pocket, classic, wire and tool rows");
        int[] counts={route==0?1:2,1,1,1,2};
        for(int i=0;i<5;i++){
            check((Boolean)inputClass.getMethod("isDestroy").invoke(inputs.get(i)),"native material destruction "+i);
            check((Boolean)inputClass.getMethod("isItemCount").invoke(inputs.get(i)),"physical item counting "+i);
            check(((Float)inputClass.getMethod("getAmount").invoke(inputs.get(i)))==counts[i],"correct material count "+i);
        }
        List<?> bases=(List<?>)inputClass.getMethod("getItems").invoke(inputs.get(0));
        if(route==0){
            check((Boolean)inputClass.getMethod("isEmptyContainer").invoke(inputs.get(0)),"source box must be empty");
            check(bases.size()==2,"two vanilla lunchbox variants");
        }else{
            check(!(Boolean)inputClass.getMethod("isEmptyContainer").invoke(inputs.get(0)),"metal route has no source-box restriction");
            check(bases.size()==1&&bases.get(0).toString().equals("Base.SmallSheetMetal"),"two small metal sheets route");
        }
        Set<?> watches=new HashSet<Object>((List<?>)inputClass.getMethod("getItems").invoke(inputs.get(1)));
        check(watches.size()==6,"six digital watch variants");
        for(Object watch:watches)check(watch.toString().contains("_Digital"),"digital watch family");
        List<?> pocket=(List<?>)inputClass.getMethod("getItems").invoke(inputs.get(2));
        check(pocket.size()==1&&pocket.get(0).toString().equals("Base.Pocketwatch"),"one actual pocketwatch");
        Set<?> classics=new HashSet<Object>((List<?>)inputClass.getMethod("getItems").invoke(inputs.get(3)));
        check(classics.size()==8,"eight classic watch variants");
        for(Object watch:classics)check(watch.toString().contains("_Classic")&&!watches.contains(watch),"disjoint classic family");
        List<?> wires=(List<?>)inputClass.getMethod("getItems").invoke(inputs.get(4));
        check(wires.size()==1&&wires.get(0).toString().equals("Base.ElectricWire"),"two physical wires");
        check((Boolean)inputClass.getMethod("isKeep").invoke(inputs.get(5)),"screwdriver retained");
        check(((Integer)recipeClass.getMethod("getRequiredSkillCount").invoke(recipe))==0,"no extra skill gate");
        check(((Integer)recipeClass.getMethod("getOutputCount").invoke(recipe))==1,"one native output");
        check("SuQingFreshnessLunchbox".equals(recipeClass.getMethod("getCategory").invoke(recipe)),"dedicated native crafting category");
        check("SuQingFreshnessLunchbox.Crafting.TestItem".equals(value(recipeBlock,"OnTest")),"input predicate");
        check("SuQingFreshnessLunchbox.Crafting.OnCreate".equals(value(recipeBlock,"OnCreate")),"native creation callback");
        List io=(List)recipeClass.getMethod("getIoLines").invoke(recipe);
        Object pocketRow=inputs.get(2);
        int pos=io.indexOf(pocketRow);
        System.out.println(name+" lines="+io.size()+" pos="+pos+" "+recipeClass.getMethod("getScriptObjectFullType").invoke(recipe));
        check(pos>=0,"pocket in IO");
        check((Boolean)inputClass.getMethod("isDestroy").invoke(pocketRow),"consumed");
        check(inputs.remove(pocketRow)&&io.remove(pocketRow),"remove same reference");
        check(inputs.size()==5 && (Integer)recipeClass.getMethod("getInputCount").invoke(recipe)==5,"native count");
        check((Boolean)inputClass.getMethod("isKeep").invoke(inputs.get(4)),"screwdriver stays");
        check((Integer)recipeClass.getMethod("getOutputCount").invoke(recipe)==1,"one output");
        ((List)inputs).add(2,pocketRow);io.add(pos,pocketRow);
        check((Integer)recipeClass.getMethod("getIndexForIO",Class.forName("zombie.scripting.entity.components.crafting.CraftRecipe$IOScript")).invoke(recipe,pocketRow)==pos,"index restored");
        }
        for(int i=1;i<args.length;i++){
            String file=args[i];
            Object[] result=thread.pcall(LuaCompiler.loadstring(Files.readString(Paths.get(file)),file,env),new Object[0]);
            if(!Boolean.TRUE.equals(result[0]))throw new AssertionError(file+Arrays.toString(result));
            if(result.length>1&&result[1] instanceof String) System.out.println(result[1]);
        }
        System.out.println("native recipe + Lua bridge OK "+checks);
    }
}
